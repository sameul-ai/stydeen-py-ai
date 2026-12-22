import { Body, Controller, Get, Patch, Req, UseGuards } from '@nestjs/common';
import { IsArray, IsOptional, IsString } from 'class-validator';
import { JwtAuthGuard } from '../auth/auth.guard';
import { PrismaService } from '../prisma/prisma.service';

class UpdateProfileDto {
  @IsOptional()
  @IsString()
  displayName?: string;

  @IsOptional()
  @IsString()
  locale?: string;

  @IsOptional()
  @IsArray()
  primaryUses?: string[];
}

@Controller('me')
@UseGuards(JwtAuthGuard)
export class MeController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  getProfile(@Req() req: any) {
    return this.prisma.user.findUnique({
      where: { id: req.user.sub },
      select: { id: true, email: true, displayName: true, locale: true, primaryUses: true, createdAt: true },
    });
  }

  @Patch()
  updateProfile(@Req() req: any, @Body() dto: UpdateProfileDto) {
    return this.prisma.user.update({
      where: { id: req.user.sub },
      data: dto,
      select: { id: true, email: true, displayName: true, locale: true, primaryUses: true },
    });
  }

  @Get('settings')
  async getSettings(@Req() req: any) {
    const rows = await this.prisma.userSetting.findMany({ where: { userId: req.user.sub } });
    return Object.fromEntries(rows.map((r) => [r.key, r.value]));
  }

  @Patch('settings')
  async patchSettings(@Req() req: any, @Body() body: Record<string, unknown>) {
    const entries = Object.entries(body);
    for (const [key, value] of entries) {
      await this.prisma.userSetting.upsert({
        where: { userId_key: { userId: req.user.sub, key } },
        update: { value: value as any },
        create: { userId: req.user.sub, key, value: value as any },
      });
    }
    return this.getSettings(req);
  }
}
