ALTER TABLE connection_requests DROP CONSTRAINT connection_requests_status_check;
ALTER TABLE connection_requests ADD CONSTRAINT connection_requests_status_check
 CHECK(status IN ('PENDING','ACCEPTED','REJECTED','CANCELLED','DISCONNECTED'));
