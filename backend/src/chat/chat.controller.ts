import { Body, Controller, Param, Post, Req, Res, UseGuards } from '@nestjs/common';
import { IsString, MinLength } from 'class-validator';
import { Response } from 'express';
import { JwtAuthGuard } from '../auth/auth.guard';
import { ChatService } from './chat.service';

class SendMessageDto {
  @IsString()
  @MinLength(1)
  content!: string;
}

@Controller('conversations')
@UseGuards(JwtAuthGuard)
export class ChatController {
  constructor(private readonly chat: ChatService) {}

  @Post(':id/messages')
  async sendMessage(
    @Req() req: any,
    @Param('id') id: string,
    @Body() dto: SendMessageDto,
    @Res() res: Response,
  ) {
    await this.chat.streamMessage(req.user.sub, id, dto.content, res);
  }
}
