import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { AuthController } from './auth/auth.controller';
import { AuthService } from './auth/auth.service';
import { HealthController } from './health/health.controller';
import { PlacesController } from './places/places.controller';
import { PrismaService } from './prisma/prisma.service';
import { SyncController } from './sync/sync.controller';

@Module({
  imports: [
    JwtModule.register({
      secret: process.env.JWT_ACCESS_SECRET ?? 'dev-secret',
      signOptions: { expiresIn: '15m' },
    }),
  ],
  controllers: [HealthController, AuthController, PlacesController, SyncController],
  providers: [PrismaService, AuthService],
})
export class AppModule {}
