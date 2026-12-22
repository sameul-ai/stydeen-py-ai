import { Body, Controller, Post } from '@nestjs/common';
import { IsEmail, IsString, Length } from 'class-validator';
import { AuthService } from './auth.service';

class EmailStartDto {
  @IsEmail()
  email!: string;
}

class EmailVerifyDto {
  @IsEmail()
  email!: string;

  @IsString()
  @Length(6, 6)
  code!: string;
}

class RefreshDto {
  @IsString()
  refreshToken!: string;
}

@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post('email/start')
  start(@Body() dto: EmailStartDto) {
    return this.auth.startEmailOtp(dto.email);
  }

  @Post('email/verify')
  verify(@Body() dto: EmailVerifyDto) {
    return this.auth.verifyEmailOtp(dto.email, dto.code);
  }

  @Post('refresh')
  refresh(@Body() dto: RefreshDto) {
    return this.auth.refresh(dto.refreshToken);
  }

  @Post('logout')
  logout(@Body() dto: RefreshDto) {
    return this.auth.logout(dto.refreshToken);
  }
}
