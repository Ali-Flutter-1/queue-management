BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "branch" ADD COLUMN "address" text NOT NULL DEFAULT ''::text;
ALTER TABLE "branch" ADD COLUMN "lat" double precision;
ALTER TABLE "branch" ADD COLUMN "lng" double precision;

--
-- MIGRATION VERSION FOR queue
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('queue', '20261211054632692', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261211054632692', "timestamp" = now();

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
