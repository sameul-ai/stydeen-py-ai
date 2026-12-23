import {
  BadRequestException,
  HttpException,
  HttpStatus,
  Injectable,
  InternalServerErrorException,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { createHash, randomBytes, randomInt } from 'crypto';
import * as nodemailer from 'nodemailer';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class AuthService {
  private readonly transporter: nodemailer.Transporter | null;

  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
  ) {
    if (process.env.SMTP_HOST && process.env.SMTP_USER && process.env.SMTP_PASS) {
      this.transporter = nodemailer.createTransport({
        host: process.env.SMTP_HOST,
        port: Number(process.env.SMTP_PORT || 587),
        secure: process.env.SMTP_SECURE === 'true',
        auth: {
          user: process.env.SMTP_USER,
          pass: process.env.SMTP_PASS,
        },
      });
    } else {
      this.transporter = null;
    }
  }

  private hash(value: string): string {
    return createHash('sha256').update(value).digest('hex');
  }

  private async issueTokens(userId: string, email: string) {
    const accessSecret = process.env.JWT_ACCESS_SECRET;
    const refreshSecret = process.env.JWT_REFRESH_SECRET;
    if (!accessSecret || !refreshSecret) {
      throw new InternalServerErrorException('Configuration JWT manquante sur le serveur.');
    }

    const accessToken = await this.jwt.signAsync(
      { sub: userId, email },
      { secret: accessSecret, expiresIn: '15m' },
    );

    const rawRefresh = randomBytes(48).toString('base64url');
    const expiresAt = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000);
    await this.prisma.refreshToken.create({
      data: {
        userId,
        tokenHash: this.hash(rawRefresh),
        expiresAt,
      },
    });

    return { accessToken, refreshToken: rawRefresh, expiresIn: 900 };
  }

  async startEmailOtp(emailRaw: string) {
    const email = emailRaw.trim().toLowerCase();
    if (!email.includes('@')) {
      throw new BadRequestException('Adresse e-mail invalide.');
    }

    if (!process.env.BREVO_API_KEY && !this.transporter) {
      throw new InternalServerErrorException(
        'Aucun service d e-mail configure (BREVO_API_KEY ou SMTP).',
      );
    }

    const recent = await this.prisma.otpCode.findFirst({
      where: { email },
      orderBy: { createdAt: 'desc' },
    });

    if (recent?.lockedUntil && recent.lockedUntil > new Date()) {
      throw new HttpException(
        'Trop de tentatives. Reessayez plus tard.',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    if (recent && Date.now() - recent.createdAt.getTime() < 30_000) {
      throw new HttpException(
        'Veuillez attendre 30 secondes avant de demander un nouveau code.',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    const code = randomInt(0, 1_000_000).toString().padStart(6, '0');
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000);

    await this.prisma.otpCode.create({
      data: {
        email,
        codeHash: this.hash(code),
        expiresAt,
      },
    });

    const subject = 'Code de connexion STYDEEN PY AI';
    const bodyText = `Votre code de verification STYDEEN PY AI est : ${code}. Il expire dans 10 minutes.`;
    if (process.env.BREVO_API_KEY) {
      const resp = await fetch('https://api.brevo.com/v3/smtp/email', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'api-key': process.env.BREVO_API_KEY,
        },
        body: JSON.stringify({
          sender: { name: 'STYDEEN PY AI', email: process.env.SMTP_USER || 'Stydeepystudio@gmail.com' },
          to: [{ email }],
          subject,
          textContent: bodyText,
        }),
      });
      if (!resp.ok) {
        const err = await resp.text();
        throw new InternalServerErrorException(`Erreur Brevo (${resp.status}): ${err.slice(0, 200)}`);
      }
    } else if (this.transporter) {
      await this.transporter.sendMail({
        from: process.env.SMTP_FROM || process.env.SMTP_USER,
        to: email,
        subject,
        text: bodyText,
      });
    }

    return { sent: true, cooldownSeconds: 30 };
  }

  async verifyEmailOtp(emailRaw: string, code: string) {
    const email = emailRaw.trim().toLowerCase();
    const record = await this.prisma.otpCode.findFirst({
      where: { email, consumed: false },
      orderBy: { createdAt: 'desc' },
    });

    if (!record) {
      throw new UnauthorizedException('Aucun code actif pour cette adresse.');
    }

    if (record.lockedUntil && record.lockedUntil > new Date()) {
      throw new HttpException(
        'Compte temporairement bloque apres 5 essais infructueux.',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    if (record.expiresAt < new Date()) {
      throw new UnauthorizedException('Le code a expire. Demandez un nouveau code.');
    }

    if (record.codeHash !== this.hash(code.trim())) {
      const nextAttempts = record.attempts + 1;
      await this.prisma.otpCode.update({
        where: { id: record.id },
        data: {
          attempts: nextAttempts,
          lockedUntil: nextAttempts >= 5 ? new Date(Date.now() + 15 * 60 * 1000) : null,
        },
      });
      throw new UnauthorizedException('Code incorrect.');
    }

    await this.prisma.otpCode.update({
      where: { id: record.id },
      data: { consumed: true },
    });

    let user = await this.prisma.user.findUnique({ where: { email } });
    if (!user) {
      user = await this.prisma.user.create({
        data: { email, locale: 'fr' },
      });
    }

    const tokens = await this.issueTokens(user.id, user.email);
    const needsProfile = !user.displayName || user.displayName.trim().length === 0;
    return { ...tokens, needsProfile, user: { id: user.id, email: user.email, displayName: user.displayName } };
  }

  async refresh(rawRefresh: string) {
    const hashed = this.hash(rawRefresh.trim());
    const stored = await this.prisma.refreshToken.findUnique({
      where: { tokenHash: hashed },
      include: { user: true },
    });

    if (!stored || stored.revoked || stored.expiresAt < new Date()) {
      throw new UnauthorizedException('Jeton de renouvellement invalide ou expire.');
    }

    await this.prisma.refreshToken.update({
      where: { id: stored.id },
      data: { revoked: true },
    });

    return this.issueTokens(stored.user.id, stored.user.email);
  }

  async logout(rawRefresh: string) {
    if (!rawRefresh) return { loggedOut: true };
    const hashed = this.hash(rawRefresh.trim());
    await this.prisma.refreshToken.updateMany({
      where: { tokenHash: hashed },
      data: { revoked: true },
    });
    return { loggedOut: true };
  }
}
