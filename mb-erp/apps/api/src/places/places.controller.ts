import { Body, Controller, Get, Post } from '@nestjs/common';
import { createPlaceSchema, createProjectSchema } from '@mb-erp/shared';
import { PrismaService } from '../prisma/prisma.service';

@Controller()
export class PlacesController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('places')
  listPlaces() {
    return this.prisma.place.findMany({
      where: { deletedAt: null },
      orderBy: { createdAt: 'desc' },
    });
  }

  @Post('places')
  createPlace(@Body() body: unknown) {
    const data = createPlaceSchema.parse(body);
    return this.prisma.place.create({
      data: {
        id: data.id,
        code: data.code,
        name: data.name,
        type: data.type,
        districtId: data.districtId,
        block: data.block,
        village: data.village,
        geofenceM: data.geofenceM,
        address: data.address,
      },
    });
  }

  @Get('projects')
  listProjects() {
    return this.prisma.project.findMany({
      include: { place: true, operator: true, towerType: true },
      orderBy: { createdAt: 'desc' },
    });
  }

  @Post('projects')
  async createProject(@Body() body: unknown) {
    const data = createProjectSchema.parse(body);
    const activeTowerSites = await this.prisma.project.count({
      where: { status: 'IN_PROGRESS', place: { type: 'TOWER_SITE' } },
    });
    const project = await this.prisma.project.create({
      data: {
        id: data.id,
        placeId: data.placeId,
        code: data.code,
        projectType: data.projectType,
        operatorId: data.operatorId,
        towerTypeId: data.towerTypeId,
        operatorRef: data.operatorRef,
        contractValuePaise: BigInt(data.contractValuePaise),
        plannedDays: data.plannedDays,
      },
    });
    return {
      project,
      warning: activeTowerSites >= 5 ? 'MAX_ACTIVE_SITES_WARNING' : null,
    };
  }
}
