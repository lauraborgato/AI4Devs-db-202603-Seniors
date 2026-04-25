-- ============= 1. Create Lookup Tables =============

CREATE TABLE "PositionStatus" (
  "id" SERIAL NOT NULL,
  "name" VARCHAR(50) NOT NULL UNIQUE,
  "description" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "PositionStatus_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ApplicationStatus" (
  "id" SERIAL NOT NULL,
  "name" VARCHAR(50) NOT NULL UNIQUE,
  "description" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "ApplicationStatus_pkey" PRIMARY KEY ("id")
);

-- ============= 2. Add soft delete to Candidate =============

ALTER TABLE "Candidate" ADD COLUMN "deletedAt" TIMESTAMP(3);

-- ============= 3. Create Address Table =============

CREATE TABLE "Address" (
  "id" SERIAL NOT NULL,
  "candidateId" INTEGER NOT NULL UNIQUE,
  "street" VARCHAR(255),
  "city" VARCHAR(100),
  "state" VARCHAR(100),
  "zipCode" VARCHAR(20),
  "country" VARCHAR(100),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "Address_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Address_candidateId_fkey" FOREIGN KEY ("candidateId") REFERENCES "Candidate"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX "Address_candidateId_idx" ON "Address"("candidateId");

-- ============= 4. Migrate existing address data =============
-- Attempts to parse the old address field and create Address records
-- If parsing fails, leaves address as NULL for manual entry later

INSERT INTO "Address" ("candidateId", "city", "country", "createdAt", "updatedAt")
SELECT "id", "address", 'Not Specified', NOW(), NOW()
FROM "Candidate"
WHERE "address" IS NOT NULL AND "address" != ''
ON CONFLICT ("candidateId") DO NOTHING;

-- ============= 5. Create organizational tables =============

CREATE TABLE "Company" (
  "id" SERIAL NOT NULL,
  "name" VARCHAR(255) NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  "deletedAt" TIMESTAMP(3),
  CONSTRAINT "Company_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Employee" (
  "id" SERIAL NOT NULL,
  "companyId" INTEGER NOT NULL,
  "name" VARCHAR(255) NOT NULL,
  "email" VARCHAR(255) NOT NULL UNIQUE,
  "role" VARCHAR(100) NOT NULL,
  "isActive" BOOLEAN NOT NULL DEFAULT true,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  "deletedAt" TIMESTAMP(3),
  CONSTRAINT "Employee_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Employee_companyId_fkey" FOREIGN KEY ("companyId") REFERENCES "Company"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "Employee_companyId_idx" ON "Employee"("companyId");

-- ============= 6. Create interview flow tables =============

CREATE TABLE "InterviewType" (
  "id" SERIAL NOT NULL,
  "name" VARCHAR(100) NOT NULL UNIQUE,
  "description" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  "deletedAt" TIMESTAMP(3),
  CONSTRAINT "InterviewType_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "InterviewFlow" (
  "id" SERIAL NOT NULL,
  "description" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  "deletedAt" TIMESTAMP(3),
  CONSTRAINT "InterviewFlow_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "InterviewStep" (
  "id" SERIAL NOT NULL,
  "interviewFlowId" INTEGER NOT NULL,
  "interviewTypeId" INTEGER NOT NULL,
  "name" VARCHAR(255) NOT NULL,
  "orderIndex" INTEGER NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  "deletedAt" TIMESTAMP(3),
  CONSTRAINT "InterviewStep_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "InterviewStep_interviewFlowId_fkey" FOREIGN KEY ("interviewFlowId") REFERENCES "InterviewFlow"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "InterviewStep_interviewTypeId_fkey" FOREIGN KEY ("interviewTypeId") REFERENCES "InterviewType"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  UNIQUE("interviewFlowId", "orderIndex")
);

CREATE INDEX "InterviewStep_interviewFlowId_idx" ON "InterviewStep"("interviewFlowId");
CREATE INDEX "InterviewStep_interviewTypeId_idx" ON "InterviewStep"("interviewTypeId");

-- ============= 7. Create Position table =============

CREATE TABLE "Position" (
  "id" SERIAL NOT NULL,
  "companyId" INTEGER NOT NULL,
  "interviewFlowId" INTEGER NOT NULL,
  "statusId" INTEGER NOT NULL,
  "title" VARCHAR(255) NOT NULL,
  "description" TEXT,
  "isVisible" BOOLEAN NOT NULL DEFAULT true,
  "location" VARCHAR(255),
  "salaryMin" NUMERIC(12,2),
  "salaryMax" NUMERIC(12,2),
  "employmentType" VARCHAR(50),
  "applicationDeadline" TIMESTAMP(3),
  "contactInfo" VARCHAR(255),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  "deletedAt" TIMESTAMP(3),
  CONSTRAINT "Position_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Position_companyId_fkey" FOREIGN KEY ("companyId") REFERENCES "Company"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "Position_interviewFlowId_fkey" FOREIGN KEY ("interviewFlowId") REFERENCES "InterviewFlow"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "Position_statusId_fkey" FOREIGN KEY ("statusId") REFERENCES "PositionStatus"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "Position_companyId_idx" ON "Position"("companyId");
CREATE INDEX "Position_interviewFlowId_idx" ON "Position"("interviewFlowId");
CREATE INDEX "Position_statusId_idx" ON "Position"("statusId");

-- ============= 8. Create PositionDetails table =============

CREATE TABLE "PositionDetails" (
  "id" SERIAL NOT NULL,
  "positionId" INTEGER NOT NULL UNIQUE,
  "jobDescription" TEXT,
  "requirements" TEXT,
  "responsibilities" TEXT,
  "benefits" TEXT,
  "companyDescription" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "PositionDetails_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "PositionDetails_positionId_fkey" FOREIGN KEY ("positionId") REFERENCES "Position"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX "PositionDetails_positionId_idx" ON "PositionDetails"("positionId");

-- ============= 9. Create Application table =============

CREATE TABLE "Application" (
  "id" SERIAL NOT NULL,
  "positionId" INTEGER NOT NULL,
  "candidateId" INTEGER NOT NULL,
  "statusId" INTEGER NOT NULL,
  "applicationDate" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "notes" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  "deletedAt" TIMESTAMP(3),
  CONSTRAINT "Application_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Application_positionId_fkey" FOREIGN KEY ("positionId") REFERENCES "Position"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "Application_candidateId_fkey" FOREIGN KEY ("candidateId") REFERENCES "Candidate"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "Application_statusId_fkey" FOREIGN KEY ("statusId") REFERENCES "ApplicationStatus"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  UNIQUE("positionId", "candidateId")
);

CREATE INDEX "Application_positionId_idx" ON "Application"("positionId");
CREATE INDEX "Application_candidateId_idx" ON "Application"("candidateId");
CREATE INDEX "Application_statusId_idx" ON "Application"("statusId");

-- ============= 10. Create Interview table =============

CREATE TABLE "Interview" (
  "id" SERIAL NOT NULL,
  "applicationId" INTEGER NOT NULL,
  "interviewStepId" INTEGER NOT NULL,
  "employeeId" INTEGER NOT NULL,
  "interviewDate" TIMESTAMP(3) NOT NULL,
  "result" VARCHAR(50),
  "score" INTEGER,
  "notes" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  "deletedAt" TIMESTAMP(3),
  CONSTRAINT "Interview_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Interview_applicationId_fkey" FOREIGN KEY ("applicationId") REFERENCES "Application"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "Interview_interviewStepId_fkey" FOREIGN KEY ("interviewStepId") REFERENCES "InterviewStep"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "Interview_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES "Employee"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "Interview_applicationId_idx" ON "Interview"("applicationId");
CREATE INDEX "Interview_interviewStepId_idx" ON "Interview"("interviewStepId");
CREATE INDEX "Interview_employeeId_idx" ON "Interview"("employeeId");

-- ============= 11. Add soft delete columns to existing tables =============

ALTER TABLE "Education" ADD COLUMN IF NOT EXISTS "deletedAt" TIMESTAMP(3);
ALTER TABLE "WorkExperience" ADD COLUMN IF NOT EXISTS "deletedAt" TIMESTAMP(3);
ALTER TABLE "Resume" ADD COLUMN IF NOT EXISTS "deletedAt" TIMESTAMP(3);

-- ============= 12. Seed data =============

-- Seed PositionStatus
INSERT INTO "PositionStatus" ("name", "description", "updatedAt") VALUES
  ('open', 'Position is actively accepting applications', NOW()),
  ('closed', 'Position is no longer accepting applications', NOW()),
  ('filled', 'Position has been filled', NOW()),
  ('on_hold', 'Position is temporarily on hold', NOW()),
  ('cancelled', 'Position has been cancelled', NOW())
ON CONFLICT ("name") DO NOTHING;

-- Seed ApplicationStatus
INSERT INTO "ApplicationStatus" ("name", "description", "updatedAt") VALUES
  ('submitted', 'Application has been submitted', NOW()),
  ('reviewing', 'Application is under review', NOW()),
  ('shortlisted', 'Candidate has been shortlisted', NOW()),
  ('interview_scheduled', 'Interview has been scheduled', NOW()),
  ('rejected', 'Application has been rejected', NOW()),
  ('accepted', 'Candidate has been accepted', NOW()),
  ('offer_extended', 'Job offer has been extended', NOW()),
  ('offer_accepted', 'Candidate accepted the offer', NOW()),
  ('offer_declined', 'Candidate declined the offer', NOW())
ON CONFLICT ("name") DO NOTHING;

-- Seed InterviewType
INSERT INTO "InterviewType" ("name", "description", "updatedAt") VALUES
  ('Phone Screen', 'Initial phone screening with HR or recruiter', NOW()),
  ('Technical', 'Technical skills assessment interview', NOW()),
  ('Behavioral', 'Behavioral and cultural fit interview', NOW()),
  ('System Design', 'System design and architecture interview', NOW()),
  ('Final Round', 'Final interview with decision makers', NOW()),
  ('Coding Challenge', 'Live coding or take-home coding assessment', NOW())
ON CONFLICT ("name") DO NOTHING;

-- Seed InterviewFlow
INSERT INTO "InterviewFlow" ("description", "updatedAt") VALUES
  ('Standard Recruitment Flow: Phone → Technical → Behavioral → Final', NOW())
ON CONFLICT DO NOTHING;

-- Seed InterviewStep (assuming InterviewFlow id=1)
INSERT INTO "InterviewStep" ("interviewFlowId", "interviewTypeId", "name", "orderIndex", "updatedAt") VALUES
  (1, 1, 'Phone Screen', 1, NOW()),
  (1, 2, 'Technical Assessment', 2, NOW()),
  (1, 3, 'Behavioral Interview', 3, NOW()),
  (1, 5, 'Final Interview', 4, NOW())
ON CONFLICT ("interviewFlowId", "orderIndex") DO NOTHING;

-- Seed Company
INSERT INTO "Company" ("name", "updatedAt") VALUES
  ('Default Company', NOW())
ON CONFLICT DO NOTHING;

-- Seed Employee (assuming Company id=1)
INSERT INTO "Employee" ("companyId", "name", "email", "role", "updatedAt") VALUES
  (1, 'Alice Johnson', 'alice.johnson@company.com', 'Recruiter', NOW()),
  (1, 'Bob Smith', 'bob.smith@company.com', 'Technical Lead', NOW()),
  (1, 'Carol White', 'carol.white@company.com', 'HR Manager', NOW())
ON CONFLICT ("email") DO NOTHING;
