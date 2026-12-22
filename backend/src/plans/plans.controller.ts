import { Controller, Get, Req, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/auth.guard';
import { PrismaService } from '../prisma/prisma.service';

@Controller()
export class PlansController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('plans')
  getPlans() {
    // Regle 5 : aucun prix ni nom de plan code en dur. Retourne [] si rien n est configure en base.
    return this.prisma.plan.findMany({
      where: { active: true },
      select: {
        id: true,
        storeProductId: true,
        displayName: true,
        description: true,
        entitlements: true,
      },
    });
  }

  @Get('usage')
  @UseGuards(JwtAuthGuard)
  async getUsage(@Req() req: any) {
    const row = await this.prisma.usageCounter.findUnique({ where: { userId: req.user.sub } });
    return row ?? { window5hCount: 0, window5hReset: null, windowWeekCount: 0, windowWeekReset: null };
  }
}
