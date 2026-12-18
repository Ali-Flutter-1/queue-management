BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "admin_audit_event" (
    "id" bigserial PRIMARY KEY,
    "actorUserId" bigint NOT NULL,
    "businessId" bigint NOT NULL,
    "action" text NOT NULL,
    "fromValue" text,
    "toValue" text,
    "at" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "admin_audit_business_idx" ON "admin_audit_event" USING btree ("businessId", "at");


--
-- MIGRATION VERSION FOR queue
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('queue', '20261218053709871', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218053709871', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260129181112269', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129181112269', "timestamp" = now();


COMMIT;
