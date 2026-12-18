import { Body, Controller, Get, Post, Query } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Controller('sync')
export class SyncController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('pull')
  async pull(@Query('cursor') cursor?: string) {
    const since = cursor ? new Date(cursor) : new Date(0);
    const [places, projects, activities] = await Promise.all([
      this.prisma.place.findMany({ where: { updatedAt: { gt: since }, deletedAt: null }, take: 500 }),
      this.prisma.project.findMany({ where: { updatedAt: { gt: since } }, take: 500 }),
      this.prisma.activity.findMany(),
    ]);

    return {
      changes: { places, projects, activities },
      nextCursor: new Date().toISOString(),
      serverTime: new Date().toISOString(),
    };
  }

  @Post('push')
  push(@Body() body: { items?: Array<{ id: string; entity: string; op: string }> }) {
    const items = body.items ?? [];
    return {
      results: items.map((item) => ({
        id: item.id,
        status: 'OK',
        serverVersion: 1,
      })),
    };
  }
}
