import { ArgumentsHost, Catch, ExceptionFilter, HttpException, HttpStatus } from '@nestjs/common';
import { Response } from 'express';

@Catch()
export class Rfc7807ExceptionFilter implements ExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();

    const status =
      exception instanceof HttpException ? exception.getStatus() : HttpStatus.INTERNAL_SERVER_ERROR;

    const payload =
      exception instanceof HttpException ? exception.getResponse() : 'Internal server error';

    const detail =
      typeof payload === 'string'
        ? payload
        : (payload as { message?: string | string[] }).message ?? 'Unexpected error';

    response.status(status).json({
      type: `https://errors.mb-erp/http-${status}`,
      title: HttpStatus[status] ?? 'Error',
      status,
      code: (payload as { code?: string }).code ?? `HTTP_${status}`,
      detail: Array.isArray(detail) ? detail.join('; ') : detail,
    });
  }
}
