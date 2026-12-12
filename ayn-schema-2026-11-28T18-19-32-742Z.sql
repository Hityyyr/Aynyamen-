--
-- PostgreSQL database dump
--

\restrict yfLG1cdInbvMbdnTcFoq9regTsQquiB6slzLb9NlX7F7L3lvsic7yLVcukIVTb5

-- Dumped from database version 15.19 (Debian 15.19-0+deb12u1)
-- Dumped by pg_dump version 15.19 (Debian 15.19-0+deb12u1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: access_request_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.access_request_status AS ENUM (
    'pending',
    'approved',
    'rejected'
);


--
-- Name: identity_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.identity_type AS ENUM (
    'anonymous',
    'verified'
);


--
-- Name: location_source; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.location_source AS ENUM (
    'gps',
    'manual',
    'none'
);


--
-- Name: notification_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.notification_type AS ENUM (
    'new_report',
    'urgent_report',
    'duplicate_report',
    'escalation',
    'access_request',
    'access_decision'
);


--
-- Name: report_category; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.report_category AS ENUM (
    'terrorism',
    'armed_violence',
    'explosions',
    'civilian_threat',
    'public_safety',
    'other'
);


--
-- Name: report_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.report_status AS ENUM (
    'new',
    'under_review',
    'needs_info',
    'prelim_verified',
    'unconfirmed',
    'closed'
);


--
-- Name: staff_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.staff_role AS ENUM (
    'system_admin',
    'intake_officer',
    'review_officer',
    'data_protection_officer',
    'authority_liaison'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: access_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.access_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    report_id uuid NOT NULL,
    requested_by_id uuid NOT NULL,
    justification text NOT NULL,
    legal_reference text,
    status public.access_request_status DEFAULT 'pending'::public.access_request_status NOT NULL,
    decided_by_id uuid,
    decided_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: attachments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.attachments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    report_id uuid NOT NULL,
    file_name text NOT NULL,
    mime_type text NOT NULL,
    size_bytes integer NOT NULL,
    sha256 text NOT NULL,
    storage_path text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    staff_id uuid,
    action text NOT NULL,
    entity_type text NOT NULL,
    entity_id text,
    details jsonb DEFAULT '{}'::jsonb NOT NULL,
    ip_hash text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    staff_id uuid,
    role_target public.staff_role,
    type public.notification_type NOT NULL,
    title text NOT NULL,
    body text,
    report_id uuid,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reports (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    reference_number text NOT NULL,
    secret_code_hash text NOT NULL,
    category public.report_category NOT NULL,
    description text NOT NULL,
    incident_at timestamp with time zone,
    governorate text,
    lat_enc text,
    lng_enc text,
    accuracy_m integer,
    location_source public.location_source DEFAULT 'none'::public.location_source NOT NULL,
    location_captured_at timestamp with time zone,
    identity_type public.identity_type DEFAULT 'anonymous'::public.identity_type NOT NULL,
    contact_name_enc text,
    contact_info_enc text,
    status public.report_status DEFAULT 'new'::public.report_status NOT NULL,
    risk_score integer DEFAULT 0 NOT NULL,
    risk_flags jsonb DEFAULT '[]'::jsonb NOT NULL,
    duplicate_of_id uuid,
    ip_hash text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    escalated_at timestamp with time zone,
    escalation_note text,
    ai_insights jsonb,
    is_test boolean DEFAULT false NOT NULL
);


--
-- Name: staff; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.staff (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    email text NOT NULL,
    password_hash text NOT NULL,
    role public.staff_role NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    last_login_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    totp_secret_enc text,
    totp_enabled boolean DEFAULT false NOT NULL,
    must_change_password boolean DEFAULT true NOT NULL,
    session_version integer DEFAULT 0 NOT NULL,
    archived_at timestamp with time zone
);


--
-- Name: status_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.status_history (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    report_id uuid NOT NULL,
    from_status public.report_status,
    to_status public.report_status NOT NULL,
    note text,
    staff_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: access_requests access_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_requests
    ADD CONSTRAINT access_requests_pkey PRIMARY KEY (id);


--
-- Name: attachments attachments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attachments
    ADD CONSTRAINT attachments_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: reports reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT reports_pkey PRIMARY KEY (id);


--
-- Name: reports reports_reference_number_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT reports_reference_number_unique UNIQUE (reference_number);


--
-- Name: staff staff_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_email_unique UNIQUE (email);


--
-- Name: staff staff_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_pkey PRIMARY KEY (id);


--
-- Name: status_history status_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.status_history
    ADD CONSTRAINT status_history_pkey PRIMARY KEY (id);


--
-- Name: access_requests_report_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX access_requests_report_idx ON public.access_requests USING btree (report_id);


--
-- Name: access_requests_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX access_requests_status_idx ON public.access_requests USING btree (status);


--
-- Name: attachments_report_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX attachments_report_idx ON public.attachments USING btree (report_id);


--
-- Name: attachments_sha_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX attachments_sha_idx ON public.attachments USING btree (sha256);


--
-- Name: audit_action_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_action_idx ON public.audit_logs USING btree (action);


--
-- Name: audit_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_created_idx ON public.audit_logs USING btree (created_at);


--
-- Name: audit_staff_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_staff_idx ON public.audit_logs USING btree (staff_id);


--
-- Name: notifications_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notifications_created_idx ON public.notifications USING btree (created_at);


--
-- Name: notifications_role_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notifications_role_idx ON public.notifications USING btree (role_target);


--
-- Name: notifications_staff_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notifications_staff_idx ON public.notifications USING btree (staff_id, is_read);


--
-- Name: reports_category_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX reports_category_idx ON public.reports USING btree (category);


--
-- Name: reports_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX reports_created_idx ON public.reports USING btree (created_at);


--
-- Name: reports_ip_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX reports_ip_idx ON public.reports USING btree (ip_hash);


--
-- Name: reports_is_test_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX reports_is_test_idx ON public.reports USING btree (is_test);


--
-- Name: reports_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX reports_status_idx ON public.reports USING btree (status);


--
-- Name: staff_role_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX staff_role_idx ON public.staff USING btree (role);


--
-- Name: status_history_report_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX status_history_report_idx ON public.status_history USING btree (report_id);


--
-- Name: access_requests access_requests_decided_by_id_staff_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_requests
    ADD CONSTRAINT access_requests_decided_by_id_staff_id_fk FOREIGN KEY (decided_by_id) REFERENCES public.staff(id) ON DELETE SET NULL;


--
-- Name: access_requests access_requests_report_id_reports_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_requests
    ADD CONSTRAINT access_requests_report_id_reports_id_fk FOREIGN KEY (report_id) REFERENCES public.reports(id) ON DELETE CASCADE;


--
-- Name: access_requests access_requests_requested_by_id_staff_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_requests
    ADD CONSTRAINT access_requests_requested_by_id_staff_id_fk FOREIGN KEY (requested_by_id) REFERENCES public.staff(id) ON DELETE CASCADE;


--
-- Name: attachments attachments_report_id_reports_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attachments
    ADD CONSTRAINT attachments_report_id_reports_id_fk FOREIGN KEY (report_id) REFERENCES public.reports(id) ON DELETE CASCADE;


--
-- Name: audit_logs audit_logs_staff_id_staff_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_staff_id_staff_id_fk FOREIGN KEY (staff_id) REFERENCES public.staff(id) ON DELETE SET NULL;


--
-- Name: notifications notifications_report_id_reports_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_report_id_reports_id_fk FOREIGN KEY (report_id) REFERENCES public.reports(id) ON DELETE CASCADE;


--
-- Name: notifications notifications_staff_id_staff_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_staff_id_staff_id_fk FOREIGN KEY (staff_id) REFERENCES public.staff(id) ON DELETE CASCADE;


--
-- Name: status_history status_history_report_id_reports_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.status_history
    ADD CONSTRAINT status_history_report_id_reports_id_fk FOREIGN KEY (report_id) REFERENCES public.reports(id) ON DELETE CASCADE;


--
-- Name: status_history status_history_staff_id_staff_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.status_history
    ADD CONSTRAINT status_history_staff_id_staff_id_fk FOREIGN KEY (staff_id) REFERENCES public.staff(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict yfLG1cdInbvMbdnTcFoq9regTsQquiB6slzLb9NlX7F7L3lvsic7yLVcukIVTb5

