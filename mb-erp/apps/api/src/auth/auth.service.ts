import { ForbiddenException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ErrorCode } from '@mb-erp/shared';
import * as crypto from 'node:crypto';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
  ) {}

  async requestOtp(phone: string, ip?: string) {
    const user = await this.prisma.user.findUnique({ where: { phone } });
    if (!user || user.status !== 'ACTIVE' || user.deletedAt) {
      throw new UnauthorizedException({ code: ErrorCode.OTP_INVALID, message: 'Number not registered' });
    }

    const code = String(crypto.randomInt(100000, 999999));
    const codeHash = crypto.createHash('sha256').update(code).digest('hex');
    const expiresAt = new Date(Date.now() + 5 * 60 * 1000);

    await this.prisma.otpRequest.create({
      data: { phone, codeHash, expiresAt, ip },
    });

    // Dispatch via MSG91 in production; logged in dev mock mode
    return { sent: true, expiresInSeconds: 300 };
  }

  async verifyOtp(input: {
    phone: string;
    code: string;
    deviceId: string;
    deviceModel?: string;
    appVersion?: string;
    fcmToken?: string;
  }) {
    const user = await this.prisma.user.findUnique({ where: { phone: input.phone } });
    if (!user || user.status !== 'ACTIVE' || user.deletedAt) {
      throw new UnauthorizedException({ code: ErrorCode.OTP_INVALID, message: 'Invalid credentials' });
    }

    const otp = await this.prisma.otpRequest.findFirst({
      where: { phone: input.phone, consumedAt: null },
      orderBy: { createdAt: 'desc' },
    });
    if (!otp || otp.expiresAt < new Date()) {
      throw new UnauthorizedException({ code: ErrorCode.OTP_EXPIRED, message: 'OTP expired' });
    }
    if (otp.attempts >= 5) {
      throw new ForbiddenException({ code: ErrorCode.RATE_LIMITED, message: 'Too many OTP attempts' });
    }

    const hash = crypto.createHash('sha256').update(input.code).digest('hex');
    if (hash !== otp.codeHash) {
      await this.prisma.otpRequest.update({
        where: { id: otp.id },
        data: { attempts: { increment: 1 } },
      });
      throw new UnauthorizedException({ code: ErrorCode.OTP_INVALID, message: 'Invalid OTP' });
    }

    // Single-device binding for SUPERVISOR and OFFICE_STAFF (INC-08)
    if (user.role === 'SUPERVISOR' || user.role === 'OFFICE_STAFF') {
      const activeDevice = await this.prisma.userDevice.findFirst({
        where: { userId: user.id, isActive: true },
      });
      if (activeDevice && activeDevice.deviceId !== input.deviceId) {
        throw new ForbiddenException({
          code: ErrorCode.DEVICE_NOT_BOUND,
          message: 'New phone detected. Ask owner to reset your device.',
        });
      }
      if (!activeDevice) {
        await this.prisma.userDevice.create({
          data: {
            userId: user.id,
            deviceId: input.deviceId,
            model: input.deviceModel,
            appVersion: input.appVersion,
            fcmToken: input.fcmToken,
          },
        });
      }
    }

    await this.prisma.otpRequest.update({
      where: { id: otp.id },
      data: { consumedAt: new Date() },
    });

    const accessToken = await this.jwt.signAsync({ sub: user.id, role: user.role });
    return {
      accessToken,
      user: { id: user.id, name: user.name, role: user.role, language: user.language },
    };
  }
}
