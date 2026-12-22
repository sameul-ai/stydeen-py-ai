import { Body, Controller, Delete, Get, Param, Patch, Post, Query, Req, UseGuards } from '@nestjs/common';
import { IsBoolean, IsOptional, IsString } from 'class-validator';
import { JwtAuthGuard } from '../auth/auth.guard';
import { PrismaService } from '../prisma/prisma.service';

class CreateConversationDto {
  @IsOptional()
  @IsString()
  title?: string;

  @IsOptional()
  @IsBoolean()
  incognito?: boolean;

  @IsOptional()
  @IsString()
  projectId?: string;
}

class UpdateConversationDto {
  @IsOptional()
  @IsString()
  title?: string;

  @IsOptional()
  @IsBoolean()
  pinned?: boolean;

  @IsOptional()
  @IsBoolean()
  archived?: boolean;
}

@Controller('conversations')
@UseGuards(JwtAuthGuard)
export class ConversationsController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  list(@Req() req: any, @Query('page') page = '1') {
    const p = Math.max(1, Number(page) || 1);
    return this.prisma.conversation.findMany({
      where: { userId: req.user.sub, incognito: false, archived: false },
      orderBy: [{ pinned: 'desc' }, { updatedAt: 'desc' }],
      skip: (p - 1) * 30,
      take: 30,
    });
  }

  @Post()
  create(@Req() req: any, @Body() dto: CreateConversationDto) {
    return this.prisma.conversation.create({
      data: {
        userId: req.user.sub,
        title: dto.title || 'Nouvelle conversation',
        incognito: dto.incognito ?? false,
        projectId: dto.projectId || null,
      },
    });
  }

  @Get(':id')
  get(@Req() req: any, @Param('id') id: string) {
    return this.prisma.conversation.findFirst({
      where: { id, userId: req.user.sub },
      include: { messages: { orderBy: { createdAt: 'asc' } } },
    });
  }

  @Patch(':id')
  update(@Req() req: any, @Param('id') id: string, @Body() dto: UpdateConversationDto) {
    return this.prisma.conversation.updateMany({
      where: { id, userId: req.user.sub },
      data: dto,
    });
  }

  @Delete(':id')
  async remove(@Req() req: any, @Param('id') id: string) {
    await this.prisma.conversation.deleteMany({
      where: { id, userId: req.user.sub },
    });
    return { deleted: true };
  }
}
