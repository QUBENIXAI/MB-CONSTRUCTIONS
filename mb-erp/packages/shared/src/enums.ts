export const UserRole = {
  OWNER: 'OWNER',
  ACCOUNTS: 'ACCOUNTS',
  PM: 'PM',
  SUPERVISOR: 'SUPERVISOR',
  OFFICE_STAFF: 'OFFICE_STAFF',
  VENDOR: 'VENDOR',
  CONTRACTOR: 'CONTRACTOR',
} as const;
export type UserRole = (typeof UserRole)[keyof typeof UserRole];

export const PlaceType = {
  TOWER_SITE: 'TOWER_SITE',
  STORE: 'STORE',
  OFFICE: 'OFFICE',
} as const;
export type PlaceType = (typeof PlaceType)[keyof typeof PlaceType];

export const ProjectType = {
  NEW_TOWER: 'NEW_TOWER',
  DISMANTLING: 'DISMANTLING',
} as const;
export type ProjectType = (typeof ProjectType)[keyof typeof ProjectType];

export const ProjectStatus = {
  SURVEY: 'SURVEY',
  SURVEY_SUBMITTED: 'SURVEY_SUBMITTED',
  REWORK: 'REWORK',
  APPROVED: 'APPROVED',
  IN_PROGRESS: 'IN_PROGRESS',
  COMPLETED: 'COMPLETED',
  CLOSED: 'CLOSED',
  DROPPED: 'DROPPED',
} as const;
export type ProjectStatus = (typeof ProjectStatus)[keyof typeof ProjectStatus];

export const WorkerType = {
  LABOUR: 'LABOUR',
  OFFICE_STAFF: 'OFFICE_STAFF',
} as const;
export type WorkerType = (typeof WorkerType)[keyof typeof WorkerType];

export const AttendanceStatus = {
  PRESENT: 'PRESENT',
  ABSENT: 'ABSENT',
  NO_WORK: 'NO_WORK',
  OFFICE: 'OFFICE',
  HALF_DAY: 'HALF_DAY',
  LEAVE: 'LEAVE',
} as const;
export type AttendanceStatus = (typeof AttendanceStatus)[keyof typeof AttendanceStatus];

export const AttendanceSource = {
  FACE: 'FACE',
  MANUAL: 'MANUAL',
  IMPORTED: 'IMPORTED',
  STAFF_LOG: 'STAFF_LOG',
} as const;
export type AttendanceSource = (typeof AttendanceSource)[keyof typeof AttendanceSource];

export const ExpenseCategory = {
  LABOUR: 'LABOUR',
  FOOD: 'FOOD',
  TRANSPORT: 'TRANSPORT',
  FIXED_MATERIAL: 'FIXED_MATERIAL',
  VARIABLE_MATERIAL: 'VARIABLE_MATERIAL',
  TOOLS: 'TOOLS',
  OTHER: 'OTHER',
  NON_WORK: 'NON_WORK',
} as const;
export type ExpenseCategory = (typeof ExpenseCategory)[keyof typeof ExpenseCategory];

export const ApprovalStatus = {
  SUBMITTED: 'SUBMITTED',
  APPROVED: 'APPROVED',
  REJECTED: 'REJECTED',
} as const;
export type ApprovalStatus = (typeof ApprovalStatus)[keyof typeof ApprovalStatus];

export const MediaKind = {
  SURVEY: 'SURVEY',
  ATTENDANCE: 'ATTENDANCE',
  FACE_ENROL: 'FACE_ENROL',
  PROGRESS: 'PROGRESS',
  BILL: 'BILL',
  MATERIAL: 'MATERIAL',
  CHALLAN: 'CHALLAN',
  INVOICE: 'INVOICE',
  OTHER: 'OTHER',
} as const;
export type MediaKind = (typeof MediaKind)[keyof typeof MediaKind];

export const PayMode = {
  UPI: 'UPI',
  BANK: 'BANK',
  CASH: 'CASH',
} as const;
export type PayMode = (typeof PayMode)[keyof typeof PayMode];

export const ErrorCode = {
  OUTSIDE_GEOFENCE: 'OUTSIDE_GEOFENCE',
  GPS_INACCURATE: 'GPS_INACCURATE',
  MOCK_LOCATION: 'MOCK_LOCATION',
  ESTIMATE_REQUIRED: 'ESTIMATE_REQUIRED',
  OVER_ESTIMATE_REASON_REQUIRED: 'OVER_ESTIMATE_REASON_REQUIRED',
  BILL_PHOTO_REQUIRED: 'BILL_PHOTO_REQUIRED',
  DUPLICATE_INVOICE: 'DUPLICATE_INVOICE',
  ATTENDANCE_LOCKED: 'ATTENDANCE_LOCKED',
  WORKER_ALREADY_PRESENT: 'WORKER_ALREADY_PRESENT',
  DEVICE_NOT_BOUND: 'DEVICE_NOT_BOUND',
  OTP_INVALID: 'OTP_INVALID',
  OTP_EXPIRED: 'OTP_EXPIRED',
  RATE_LIMITED: 'RATE_LIMITED',
  FORBIDDEN_SCOPE: 'FORBIDDEN_SCOPE',
  VERSION_CONFLICT: 'VERSION_CONFLICT',
  MAX_ACTIVE_SITES_WARNING: 'MAX_ACTIVE_SITES_WARNING',
  SELF_APPROVAL_NOT_ALLOWED: 'SELF_APPROVAL_NOT_ALLOWED',
} as const;
export type ErrorCode = (typeof ErrorCode)[keyof typeof ErrorCode];
