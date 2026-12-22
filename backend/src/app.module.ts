import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { PrismaService } from './prisma/prisma.service';
import { AuthController } from './auth/auth.controller';
import { AuthService } from './auth/auth.service';
import { JwtAuthGuard } from './auth/auth.guard';
import { ChatController } from './chat/chat.controller';
import { ChatService } from './chat/chat.service';
import { ConversationsController } from './conversations/conversations.controller';
import { MeController } from './me/me.controller';
import { ProjectsController } from './projects/projects.controller';
import { MemoriesController } from './memories/memories.controller';
import { PlansController } from './plans/plans.controller';

@Module({
  imports: [JwtModule.register({})],
  controllers: [
    AuthController,
    ChatController,
    ConversationsController,
    MeController,
    ProjectsController,
    MemoriesController,
    PlansController,
  ],
  providers: [PrismaService, AuthService, JwtAuthGuard, ChatService],
})
export class AppModule {}
