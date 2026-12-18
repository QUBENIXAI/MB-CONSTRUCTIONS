import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  const defaultSettings = [
    { key: 'approval.ownerOnly', value: true },
    { key: 'petty.cashLimitPaise', value: 500000 },
    { key: 'attendance.faceThreshold', value: 0.9 },
    { key: 'geofence.defaultM', value: 200 },
    { key: 'gps.maxAccuracyM', value: 50 },
    { key: 'sites.maxActiveTower', value: 5 },
  ];

  for (const setting of defaultSettings) {
    await prisma.setting.upsert({
      where: { key: setting.key },
      update: { value: setting.value },
      create: setting,
    });
  }

  const activities = [
    { code: 'SITE_SURVEY', nameEn: 'Site Survey', nameOr: 'ସାଇଟ୍ ସର୍ଭେ', nameHi: 'साइट सर्वे', kind: 'SITE_WORK' },
    { code: 'SITE_LAYOUT', nameEn: 'Site Layout', nameOr: 'ସାଇଟ୍ ଲେଆଉଟ୍', nameHi: 'साइट लेआउट', kind: 'SITE_WORK' },
    { code: 'EXCAVATION', nameEn: 'Excavation', nameOr: 'ଖୋଳା କାମ', nameHi: 'खुदाई', kind: 'SITE_WORK' },
    { code: 'BREAKING', nameEn: 'Breaking', nameOr: 'ପଥର ଭଙ୍ଗା', nameHi: 'ब्रेकिंग', kind: 'SITE_WORK' },
    { code: 'FOUNDATION', nameEn: 'Foundation / PCC', nameOr: 'ଫାଉଣ୍ଡେସନ୍', nameHi: 'नींव / पीसीसी', kind: 'SITE_WORK' },
    { code: 'CASTING', nameEn: 'Cementing / Casting', nameOr: 'କାଷ୍ଟିଂ', nameHi: 'कास्टिंग', kind: 'SITE_WORK' },
    { code: 'CURING', nameEn: 'Curing', nameOr: 'ପାଣି ଦେବା', nameHi: 'क्यूरिंग', kind: 'SITE_WORK' },
    { code: 'ERECTION', nameEn: 'Steel / Erection', nameOr: 'ଟାୱାର ଇରେକ୍ସନ୍', nameHi: 'इरेक्शन', kind: 'SITE_WORK' },
    { code: 'ELECTRICAL_PUNCH_POINT', nameEn: 'Electrical Punch Point', nameOr: 'ଇଲେକ୍ଟ୍ରିକାଲ୍ ପଞ୍ଚ ପଏଣ୍ଟ', nameHi: 'इलेक्ट्रिकल पंच पॉइंट', kind: 'SITE_WORK' },
    { code: 'EARTHING', nameEn: 'Earthing', nameOr: 'ଆର୍ଥିଂ', nameHi: 'अर्थिंग', kind: 'SITE_WORK' },
    { code: 'DISMANTLING', nameEn: 'Dismantling', nameOr: 'ଡିସମ୍ୟାଣ୍ଟଲିଂ', nameHi: 'डिसमैंटलिंग', kind: 'SITE_WORK' },
    { code: 'MATERIAL_SHIFTING', nameEn: 'Material Shifting', nameOr: 'ମାଲ୍ ସ୍ଥାନାନ୍ତର', nameHi: 'मटेरियल शिफ्टिंग', kind: 'SITE_WORK' },
    { code: 'HANDOVER', nameEn: 'Handover', nameOr: 'ହ୍ୟାଣ୍ଡଓଭର', nameHi: 'हैंडओवर', kind: 'SITE_WORK' },
    { code: 'OFFICE', nameEn: 'Office', nameOr: 'ଅଫିସ୍', nameHi: 'ऑफिस', kind: 'OFFICE' },
    { code: 'NO_WORK', nameEn: 'No Work', nameOr: 'କାମ ନାହିଁ', nameHi: 'कोई काम नहीं', kind: 'NO_WORK' },
  ];

  for (const act of activities) {
    await prisma.activity.upsert({
      where: { code: act.code },
      update: act,
      create: act,
    });
  }

  for (const op of ['Airtel', 'Jio', 'Vi', 'BSNL']) {
    await prisma.operator.upsert({
      where: { name: op },
      update: {},
      create: { name: op },
    });
  }

  for (const dist of ['Jagatsinghpur', 'Cuttack', 'Khordha', 'Koraput', 'Puri']) {
    await prisma.district.upsert({
      where: { name: dist },
      update: {},
      create: { name: dist, state: 'Odisha' },
    });
  }
}

main()
  .finally(async () => {
    await prisma.$disconnect();
  });
