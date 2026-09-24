ALTER TABLE "MissionAssignment" ADD COLUMN "reviewStatus" TEXT;

CREATE TABLE "MissionReview" (
    "id" TEXT NOT NULL,
    "assignmentId" TEXT NOT NULL,
    "reviewerId" TEXT NOT NULL,
    "decision" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "MissionReview_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "MissionReview_reviewerId_createdAt_idx" ON "MissionReview"("reviewerId", "createdAt");
CREATE INDEX "MissionReview_assignmentId_idx" ON "MissionReview"("assignmentId");

ALTER TABLE "MissionReview" ADD CONSTRAINT "MissionReview_assignmentId_fkey" FOREIGN KEY ("assignmentId") REFERENCES "MissionAssignment"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "MissionReview" ADD CONSTRAINT "MissionReview_reviewerId_fkey" FOREIGN KEY ("reviewerId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
