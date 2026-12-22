import { Body, Controller, Delete, Get, Param, Patch, Req, UseGuards } from '@nestjs/common';
import { IsString, MinLength } from 'class-validator';
import { JwtAuthGuard } from '../auth/auth.guard';
import { PrismaService } from '../prisma/prisma.service';

class UpdateMemoryDto {
  @IsString()
  @MinLength(1)
  text!: string;
}

@Controller('memories')
@UseGuards(JwtAuthGuard)
export class MemoriesController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  list(@Req() req: any) {
    return this.prisma.memory.findMany({
      where: { userId: req.user.sub },
      orderBy: { updatedAt: 'desc' },
    });
  }

  @Patch(':id')
  update(@Req() req: any, @Param('id') id: string, @Body() dto: UpdateMemoryDto) {
    return this.prisma.memory.updateMany({
      where: { id, userId: req.user.sub },
      data: { text: dto.text },
    });
  }

  @Delete(':id')
  async removeOne(@Req() req: any, @Param('id') id: string) {
    await this.prisma.memory.deleteMany({ where: { id, userId: req.user.sub } });
    return { deleted: true };
  }

  @Delete()
  async removeAll(@Req() req: any) {
    await this.prisma.memory.deleteMany({ where: { userId: req.user.sub } });
    return { deletedAll: true };
  }
}
