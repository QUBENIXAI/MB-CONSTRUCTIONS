import { Body, Controller, Ip, Post } from '@nestjs/common';
import { otpRequestSchema, otpVerifySchema } from '@mb-erp/shared';
import { AuthService } from './auth.service';

@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post('otp/request')
  requestOtp(@Body() body: unknown, @Ip() ip: string) {
    const parsed = otpRequestSchema.parse(body);
    return this.auth.requestOtp(parsed.phone, ip);
  }

  @Post('otp/verify')
  verifyOtp(@Body() body: unknown) {
    const parsed = otpVerifySchema.parse(body);
    return this.auth.verifyOtp(parsed);
  }
}
