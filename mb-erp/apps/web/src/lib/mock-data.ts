export type SiteStatus = 'SURVEY' | 'IN_PROGRESS' | 'DELAYED' | 'COMPLETED';

export interface SiteProject {
  id: string;
  code: string;
  name: string;
  placeType: 'TOWER_SITE' | 'STORE' | 'OFFICE';
  operator: string;
  district: string;
  towerType: string;
  projectType: 'NEW_TOWER' | 'DISMANTLING';
  status: SiteStatus;
  dayCurrent: number;
  dayTotal: number;
  stage: string;
  supervisor: string;
  contractValuePaise: number;
  spentPaise: number;
  paidPaise: number;
  allowanceBudgetPaise: number;
  allowanceDrawnPaise: number;
  openFlags: number;
  workersToday: number;
  lat: number;
  lng: number;
  lastSyncIso: string;
  stages: {
    name: string;
    plannedDays: number;
    actualDays: number;
    status: 'DONE' | 'IN_PROGRESS' | 'PENDING' | 'DELAYED';
  }[];
}

export interface ApprovalItem {
  id: string;
  type: 'EXPENSE' | 'ESTIMATE' | 'ADVANCE' | 'SURVEY' | 'ATTENDANCE_CHANGE' | 'LABOUR_BILL';
  siteId: string;
  siteCode: string;
  siteName: string;
  requester: string;
  amountPaise: number;
  estimateAmountPaise?: number;
  category: string;
  description: string;
  createdAt: string;
  ageHours: number;
  distanceFromSiteM: number;
  status: 'SUBMITTED' | 'APPROVED' | 'REJECTED';
  flags: { code: string; severity: 'HIGH' | 'MEDIUM' | 'INFO'; message: string }[];
  photoLabel: string;
}

export interface RedFlagItem {
  id: string;
  rule: string;
  severity: 'HIGH' | 'MEDIUM' | 'INFO';
  siteCode: string;
  siteName: string;
  entityType: 'EXPENSE' | 'ATTENDANCE' | 'LABOUR_BILL' | 'ALLOWANCE';
  entityRef: string;
  amountAtRiskPaise: number;
  ageHours: number;
  status: 'OPEN' | 'ACCEPTED' | 'REJECTED';
  evidence: string;
}

export interface SupervisorCash {
  id: string;
  name: string;
  phone: string;
  assignedSites: string[];
  balancePaise: number;
  totalAdvancesPaise: number;
  totalApprovedSpendPaise: number;
  lastActivityIso: string;
  unsyncedHours: number;
}

export interface WorkerRecord {
  id: string;
  name: string;
  type: 'LABOUR' | 'OFFICE_STAFF';
  contractor: string;
  dayRatePaise: number;
  faceEnrolled: boolean;
  primarySite: string;
  daysThisMonth: number;
}

export interface ContractorAccount {
  id: string;
  name: string;
  phone: string;
  activeWorkers: number;
  workPayablePaise: number;
  nonWorkBalancePaise: number;
  lastBillPeriod: string;
  lastBillStatus: 'DRAFT' | 'SUBMITTED' | 'APPROVED' | 'PAID';
}

export const SITES: SiteProject[] = [
  {
    id: 'proj_khordha_01',
    code: 'KH-AIR-014',
    name: 'Jatni Industrial Tower',
    placeType: 'TOWER_SITE',
    operator: 'Airtel',
    district: 'Khordha',
    towerType: '40m GBT',
    projectType: 'NEW_TOWER',
    status: 'IN_PROGRESS',
    dayCurrent: 12,
    dayTotal: 22,
    stage: 'Cementing / Casting',
    supervisor: 'Bikash Sahoo',
    contractValuePaise: 145000000,
    spentPaise: 78400000,
    paidPaise: 62000000,
    allowanceBudgetPaise: 3200000,
    allowanceDrawnPaise: 1840000,
    openFlags: 1,
    workersToday: 14,
    lat: 20.1609,
    lng: 85.7069,
    lastSyncIso: '2026-11-29T04:10:00Z',
    stages: [
      { name: 'Site Survey & Layout', plannedDays: 2, actualDays: 2, status: 'DONE' },
      { name: 'Excavation', plannedDays: 4, actualDays: 4, status: 'DONE' },
      { name: 'Foundation / PCC', plannedDays: 4, actualDays: 5, status: 'DONE' },
      { name: 'Cementing / Casting', plannedDays: 5, actualDays: 3, status: 'IN_PROGRESS' },
      { name: 'Curing & Steel Erection', plannedDays: 5, actualDays: 0, status: 'PENDING' },
      { name: 'Electrical & Handover', plannedDays: 2, actualDays: 0, status: 'PENDING' },
    ],
  },
  {
    id: 'proj_cuttack_02',
    code: 'CT-AIR-019',
    name: 'Salipur Block 4',
    placeType: 'TOWER_SITE',
    operator: 'Airtel',
    district: 'Cuttack',
    towerType: '30m RTT',
    projectType: 'NEW_TOWER',
    status: 'DELAYED',
    dayCurrent: 18,
    dayTotal: 20,
    stage: 'Steel / Erection',
    supervisor: 'Prakash Rout',
    contractValuePaise: 112000000,
    spentPaise: 89200000,
    paidPaise: 75000000,
    allowanceBudgetPaise: 2400000,
    allowanceDrawnPaise: 2680000,
    openFlags: 2,
    workersToday: 11,
    lat: 20.478,
    lng: 86.112,
    lastSyncIso: '2026-11-28T03:00:00Z',
    stages: [
      { name: 'Site Survey & Layout', plannedDays: 2, actualDays: 3, status: 'DONE' },
      { name: 'Excavation', plannedDays: 3, actualDays: 4, status: 'DONE' },
      { name: 'Foundation / PCC', plannedDays: 4, actualDays: 5, status: 'DONE' },
      { name: 'Cementing / Casting', plannedDays: 4, actualDays: 4, status: 'DONE' },
      { name: 'Steel / Erection', plannedDays: 5, actualDays: 4, status: 'DELAYED' },
      { name: 'Electrical & Handover', plannedDays: 2, actualDays: 0, status: 'PENDING' },
    ],
  },
  {
    id: 'proj_puri_03',
    code: 'PR-JIO-008',
    name: 'Pipili Bypass',
    placeType: 'TOWER_SITE',
    operator: 'Jio',
    district: 'Puri',
    towerType: '40m GBT',
    projectType: 'NEW_TOWER',
    status: 'IN_PROGRESS',
    dayCurrent: 6,
    dayTotal: 24,
    stage: 'Excavation',
    supervisor: 'Dipak Swain',
    contractValuePaise: 158000000,
    spentPaise: 34200000,
    paidPaise: 28000000,
    allowanceBudgetPaise: 3500000,
    allowanceDrawnPaise: 960000,
    openFlags: 0,
    workersToday: 16,
    lat: 20.112,
    lng: 85.831,
    lastSyncIso: '2026-11-29T04:40:00Z',
    stages: [
      { name: 'Site Survey & Layout', plannedDays: 2, actualDays: 2, status: 'DONE' },
      { name: 'Excavation', plannedDays: 5, actualDays: 4, status: 'IN_PROGRESS' },
      { name: 'Foundation / PCC', plannedDays: 4, actualDays: 0, status: 'PENDING' },
      { name: 'Cementing / Casting', plannedDays: 5, actualDays: 0, status: 'PENDING' },
      { name: 'Curing & Steel Erection', plannedDays: 6, actualDays: 0, status: 'PENDING' },
      { name: 'Electrical & Handover', plannedDays: 2, actualDays: 0, status: 'PENDING' },
    ],
  },
  {
    id: 'proj_jajpur_04',
    code: 'JJ-AIR-021',
    name: 'Chandikhole Dismantle',
    placeType: 'TOWER_SITE',
    operator: 'Airtel',
    district: 'Jajpur',
    towerType: '40m GBT',
    projectType: 'DISMANTLING',
    status: 'SURVEY',
    dayCurrent: 1,
    dayTotal: 10,
    stage: 'Site Survey',
    supervisor: 'Bikash Sahoo',
    contractValuePaise: 48000000,
    spentPaise: 2500000,
    paidPaise: 0,
    allowanceBudgetPaise: 900000,
    allowanceDrawnPaise: 0,
    openFlags: 0,
    workersToday: 4,
    lat: 20.706,
    lng: 86.106,
    lastSyncIso: '2026-11-29T04:30:00Z',
    stages: [
      { name: 'Site Survey', plannedDays: 1, actualDays: 1, status: 'IN_PROGRESS' },
      { name: 'Dismantling', plannedDays: 6, actualDays: 0, status: 'PENDING' },
      { name: 'Transport to Trisulia Store', plannedDays: 3, actualDays: 0, status: 'PENDING' },
    ],
  },
  {
    id: 'place_trisulia',
    code: 'STR-TRS-01',
    name: 'Trisulia Central Store',
    placeType: 'STORE',
    operator: 'Internal',
    district: 'Cuttack',
    towerType: 'Store Yard',
    projectType: 'NEW_TOWER',
    status: 'COMPLETED',
    dayCurrent: 0,
    dayTotal: 0,
    stage: 'Active Store',
    supervisor: 'Ramesh Panda',
    contractValuePaise: 0,
    spentPaise: 12400000,
    paidPaise: 12400000,
    allowanceBudgetPaise: 0,
    allowanceDrawnPaise: 0,
    openFlags: 0,
    workersToday: 3,
    lat: 20.419,
    lng: 85.881,
    lastSyncIso: '2026-11-29T04:50:00Z',
    stages: [],
  },
];

export const INITIAL_APPROVALS: ApprovalItem[] = [
  {
    id: 'apr_101',
    type: 'EXPENSE',
    siteId: 'proj_cuttack_02',
    siteCode: 'CT-AIR-019',
    siteName: 'Salipur Block 4',
    requester: 'Prakash Rout',
    amountPaise: 620000,
    estimateAmountPaise: 450000,
    category: 'VARIABLE_MATERIAL',
    description: 'Local coarse sand (2 trips) + water tanker',
    createdAt: '2026-11-29T03:15:00Z',
    ageHours: 2,
    distanceFromSiteM: 18,
    status: 'SUBMITTED',
    flags: [
      {
        code: 'OVER_ESTIMATE',
        severity: 'HIGH',
        message: 'Exceeds approved estimate line (₹4,500) by ₹1,700',
      },
    ],
    photoLabel: 'Bill #15235 — Local Sand & Water Tanker',
  },
  {
    id: 'apr_102',
    type: 'EXPENSE',
    siteId: 'proj_khordha_01',
    siteCode: 'KH-AIR-014',
    siteName: 'Jatni Industrial Tower',
    requester: 'Bikash Sahoo',
    amountPaise: 320000,
    estimateAmountPaise: 350000,
    category: 'FOOD',
    description: 'Lunch & tea allowance for 14 workers (Day 12)',
    createdAt: '2026-11-29T02:40:00Z',
    ageHours: 3,
    distanceFromSiteM: 12,
    status: 'SUBMITTED',
    flags: [],
    photoLabel: 'Voucher #11084 — Food & Tea',
  },
  {
    id: 'apr_103',
    type: 'ADVANCE',
    siteId: 'proj_puri_03',
    siteCode: 'PR-JIO-008',
    siteName: 'Pipili Bypass',
    requester: 'Dipak Swain',
    amountPaise: 2500000,
    estimateAmountPaise: 2500000,
    category: 'ADVANCE',
    description: 'Excavation & PCC stage cash advance',
    createdAt: '2026-11-28T11:20:00Z',
    ageHours: 18,
    distanceFromSiteM: 8,
    status: 'SUBMITTED',
    flags: [],
    photoLabel: 'Approved Stage Estimate #EST-409',
  },
  {
    id: 'apr_104',
    type: 'LABOUR_BILL',
    siteId: 'proj_cuttack_02',
    siteCode: 'CT-AIR-019',
    siteName: 'Salipur Block 4',
    requester: 'Gouranga Ojha (Contractor)',
    amountPaise: 8424000,
    estimateAmountPaise: 7884000,
    category: 'LABOUR',
    description: 'Fortnightly labour bill (156 worker-days claimed vs 146 face-matched)',
    createdAt: '2026-11-28T09:00:00Z',
    ageHours: 21,
    distanceFromSiteM: 0,
    status: 'SUBMITTED',
    flags: [
      {
        code: 'CLAIMED_ABOVE_ATTENDANCE',
        severity: 'HIGH',
        message: '10 claimed worker-days have no face-matched attendance record (₹5,400 variance)',
      },
    ],
    photoLabel: 'Contractor Handwritten Bill #GO-Nov-02',
  },
  {
    id: 'apr_105',
    type: 'SURVEY',
    siteId: 'proj_jajpur_04',
    siteCode: 'JJ-AIR-021',
    siteName: 'Chandikhole Dismantle',
    requester: 'Bikash Sahoo',
    amountPaise: 0,
    category: 'SURVEY',
    description: 'Initial site survey, access road notes, and operator clearance photos',
    createdAt: '2026-11-29T04:10:00Z',
    ageHours: 1,
    distanceFromSiteM: 6,
    status: 'SUBMITTED',
    flags: [],
    photoLabel: 'Survey Panorama (4 photos, GPS verified)',
  },
];

export const INITIAL_FLAGS: RedFlagItem[] = [
  {
    id: 'flg_01',
    rule: 'CLAIMED_ABOVE_ATTENDANCE',
    severity: 'HIGH',
    siteCode: 'CT-AIR-019',
    siteName: 'Salipur Block 4',
    entityType: 'LABOUR_BILL',
    entityRef: 'Bill #GO-Nov-02 (Gouranga Ojha)',
    amountAtRiskPaise: 540000,
    ageHours: 21,
    status: 'OPEN',
    evidence: 'Contractor claimed 156 days; face-matched + approved manual grid has 146 days.',
  },
  {
    id: 'flg_02',
    rule: 'OVER_ESTIMATE',
    severity: 'HIGH',
    siteCode: 'CT-AIR-019',
    siteName: 'Salipur Block 4',
    entityType: 'EXPENSE',
    entityRef: 'Bill #15235 (Local Sand)',
    amountAtRiskPaise: 170000,
    ageHours: 2,
    status: 'OPEN',
    evidence: 'Expense ₹6,200 exceeds approved estimate line ₹4,500 by 37.8%.',
  },
  {
    id: 'flg_03',
    rule: 'ALLOWANCE_OVERRUN',
    severity: 'MEDIUM',
    siteCode: 'CT-AIR-019',
    siteName: 'Salipur Block 4',
    entityType: 'ALLOWANCE',
    entityRef: 'Food & Water Allowance',
    amountAtRiskPaise: 280000,
    ageHours: 14,
    status: 'OPEN',
    evidence: 'Drawn ₹26,800 against Day-0 budget ₹24,000 due to 2-day schedule slip.',
  },
  {
    id: 'flg_04',
    rule: 'NON_WORK_SEPARATED',
    severity: 'INFO',
    siteCode: 'KH-AIR-014',
    siteName: 'Jatni Industrial Tower',
    entityType: 'EXPENSE',
    entityRef: 'Puja & Site Opening',
    amountAtRiskPaise: 150000,
    ageHours: 48,
    status: 'ACCEPTED',
    evidence: 'Tagged as NON_WORK so it is excluded from tower construction unit cost.',
  },
];

export const SUPERVISOR_CASH: SupervisorCash[] = [
  {
    id: 'sup_bikash',
    name: 'Bikash Sahoo',
    phone: '+91 94370 11201',
    assignedSites: ['KH-AIR-014', 'JJ-AIR-021'],
    balancePaise: 1840000,
    totalAdvancesPaise: 6500000,
    totalApprovedSpendPaise: 4660000,
    lastActivityIso: '2026-11-29T04:10:00Z',
    unsyncedHours: 1,
  },
  {
    id: 'sup_prakash',
    name: 'Prakash Rout',
    phone: '+91 94370 11202',
    assignedSites: ['CT-AIR-019'],
    balancePaise: -240000,
    totalAdvancesPaise: 4200000,
    totalApprovedSpendPaise: 4440000,
    lastActivityIso: '2026-11-28T03:00:00Z',
    unsyncedHours: 26,
  },
  {
    id: 'sup_dipak',
    name: 'Dipak Swain',
    phone: '+91 94370 11203',
    assignedSites: ['PR-JIO-008'],
    balancePaise: 1250000,
    totalAdvancesPaise: 4000000,
    totalApprovedSpendPaise: 2750000,
    lastActivityIso: '2026-11-29T04:40:00Z',
    unsyncedHours: 0,
  },
];

export const WORKERS: WorkerRecord[] = [
  { id: 'w1', name: 'Sarat Malik', type: 'LABOUR', contractor: 'Gouranga Ojha', dayRatePaise: 54000, faceEnrolled: true, primarySite: 'KH-AIR-014', daysThisMonth: 24 },
  { id: 'w2', name: 'Kailash Jena', type: 'LABOUR', contractor: 'Gouranga Ojha', dayRatePaise: 54000, faceEnrolled: true, primarySite: 'KH-AIR-014', daysThisMonth: 22 },
  { id: 'w3', name: 'Rabi Nayak', type: 'LABOUR', contractor: 'Gouranga Ojha', dayRatePaise: 54000, faceEnrolled: true, primarySite: 'CT-AIR-019', daysThisMonth: 25 },
  { id: 'w4', name: 'Manas Bhoi', type: 'LABOUR', contractor: 'Direct Hire', dayRatePaise: 60000, faceEnrolled: true, primarySite: 'PR-JIO-008', daysThisMonth: 21 },
  { id: 'w5', name: 'Tapan Das', type: 'LABOUR', contractor: 'Kalinga Erectors', dayRatePaise: 65000, faceEnrolled: false, primarySite: 'CT-AIR-019', daysThisMonth: 19 },
  { id: 'w6', name: 'Bikash Sahoo', type: 'OFFICE_STAFF', contractor: 'MB Staff', dayRatePaise: 90000, faceEnrolled: true, primarySite: 'KH-AIR-014', daysThisMonth: 26 },
  { id: 'w7', name: 'Prakash Rout', type: 'OFFICE_STAFF', contractor: 'MB Staff', dayRatePaise: 90000, faceEnrolled: true, primarySite: 'CT-AIR-019', daysThisMonth: 25 },
];

export const CONTRACTORS: ContractorAccount[] = [
  {
    id: 'con_gouranga',
    name: 'Gouranga Ojha',
    phone: '+91 98610 44210',
    activeWorkers: 34,
    workPayablePaise: 7884000,
    nonWorkBalancePaise: 4890000,
    lastBillPeriod: '01–15 Nov 2026',
    lastBillStatus: 'SUBMITTED',
  },
  {
    id: 'con_kalinga',
    name: 'Kalinga Erectors',
    phone: '+91 98610 77890',
    activeWorkers: 18,
    workPayablePaise: 4120000,
    nonWorkBalancePaise: 0,
    lastBillPeriod: '01–15 Nov 2026',
    lastBillStatus: 'PAID',
  },
];
