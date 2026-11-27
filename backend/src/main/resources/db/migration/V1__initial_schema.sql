--
-- PostgreSQL database dump
--


-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11




--
-- Name: connection_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.connection_requests (
    id uuid NOT NULL,
    created_at timestamp(6) with time zone NOT NULL,
    message character varying(500),
    status character varying(20) NOT NULL,
    updated_at timestamp(6) with time zone NOT NULL,
    recipient_id uuid NOT NULL,
    requester_id uuid NOT NULL,
    CONSTRAINT connection_requests_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'ACCEPTED'::character varying, 'REJECTED'::character varying])::text[])))
);


--
-- Name: messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messages (
    id uuid NOT NULL,
    content character varying(2000) NOT NULL,
    created_at timestamp(6) with time zone NOT NULL,
    read_at timestamp(6) with time zone,
    connection_id uuid NOT NULL,
    sender_id uuid NOT NULL
);


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id uuid NOT NULL,
    created_at timestamp(6) with time zone NOT NULL,
    message character varying(240) NOT NULL,
    read_at timestamp(6) with time zone,
    type character varying(40) NOT NULL,
    user_id uuid NOT NULL
);


--
-- Name: profile_interests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profile_interests (
    profile_id uuid NOT NULL,
    interest character varying(80) NOT NULL
);


--
-- Name: profile_needs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profile_needs (
    profile_id uuid NOT NULL,
    need character varying(160) NOT NULL
);


--
-- Name: profile_offered_skills; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profile_offered_skills (
    profile_id uuid NOT NULL,
    skill character varying(80) NOT NULL
);


--
-- Name: profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profiles (
    id uuid NOT NULL,
    avatar_url character varying(500),
    bio character varying(600),
    birth_date date NOT NULL,
    city character varying(100) NOT NULL,
    connection_goal character varying(20) NOT NULL,
    full_name character varying(120) NOT NULL,
    state character varying(2) NOT NULL,
    updated_at timestamp(6) with time zone NOT NULL,
    user_id uuid NOT NULL
);


--
-- Name: reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reviews (
    id uuid NOT NULL,
    comment character varying(500),
    created_at timestamp(6) with time zone NOT NULL,
    rating integer NOT NULL,
    connection_id uuid NOT NULL,
    reviewed_id uuid NOT NULL,
    reviewer_id uuid NOT NULL
);


--
-- Name: user_accounts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_accounts (
    id uuid NOT NULL,
    created_at timestamp(6) with time zone NOT NULL,
    email character varying(320) NOT NULL,
    password_hash character varying(100) NOT NULL,
    recovery_expires_at timestamp(6) with time zone,
    recovery_hash character varying(64),
    recovery_requested_at timestamp(6) with time zone
);


--
-- Name: user_blocks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_blocks (
    id uuid NOT NULL,
    created_at timestamp(6) with time zone NOT NULL,
    blocked_id uuid NOT NULL,
    blocker_id uuid NOT NULL
);


--
-- Name: user_reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_reports (
    id uuid NOT NULL,
    created_at timestamp(6) with time zone NOT NULL,
    details character varying(1000),
    reason character varying(100) NOT NULL,
    status character varying(30) NOT NULL,
    reported_id uuid NOT NULL,
    reporter_id uuid NOT NULL
);


--
-- Name: user_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_settings (
    id uuid NOT NULL,
    font_size_scale double precision NOT NULL,
    high_contrast boolean NOT NULL,
    receive_ai_recommendations boolean NOT NULL,
    show_in_explore boolean NOT NULL,
    updated_at timestamp(6) with time zone NOT NULL,
    user_id uuid NOT NULL
);


--
-- Name: connection_requests connection_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_requests
    ADD CONSTRAINT connection_requests_pkey PRIMARY KEY (id);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: profile_interests profile_interests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profile_interests
    ADD CONSTRAINT profile_interests_pkey PRIMARY KEY (profile_id, interest);


--
-- Name: profile_needs profile_needs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profile_needs
    ADD CONSTRAINT profile_needs_pkey PRIMARY KEY (profile_id, need);


--
-- Name: profile_offered_skills profile_offered_skills_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profile_offered_skills
    ADD CONSTRAINT profile_offered_skills_pkey PRIMARY KEY (profile_id, skill);


--
-- Name: profiles profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);


--
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (id);


--
-- Name: user_settings uk4bos7satl9xeqd18frfeqg6tt; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_settings
    ADD CONSTRAINT uk4bos7satl9xeqd18frfeqg6tt UNIQUE (user_id);


--
-- Name: profiles uk4ixsj6aqve5pxrbw2u0oyk8bb; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT uk4ixsj6aqve5pxrbw2u0oyk8bb UNIQUE (user_id);


--
-- Name: user_blocks uk6kwyqs53ciqfxmlhquyq5socr; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_blocks
    ADD CONSTRAINT uk6kwyqs53ciqfxmlhquyq5socr UNIQUE (blocker_id, blocked_id);


--
-- Name: user_accounts ukf9sl209luxhu4rylls0h1m625; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_accounts
    ADD CONSTRAINT ukf9sl209luxhu4rylls0h1m625 UNIQUE (email);


--
-- Name: reviews uklr28tof930sr1mt5yvx36yuak; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT uklr28tof930sr1mt5yvx36yuak UNIQUE (connection_id, reviewer_id);


--
-- Name: connection_requests uklyyp10cg4hckihhsabrq6d1it; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_requests
    ADD CONSTRAINT uklyyp10cg4hckihhsabrq6d1it UNIQUE (requester_id, recipient_id);


--
-- Name: user_accounts user_accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_accounts
    ADD CONSTRAINT user_accounts_pkey PRIMARY KEY (id);


--
-- Name: user_blocks user_blocks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_blocks
    ADD CONSTRAINT user_blocks_pkey PRIMARY KEY (id);


--
-- Name: user_reports user_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_reports
    ADD CONSTRAINT user_reports_pkey PRIMARY KEY (id);


--
-- Name: user_settings user_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_settings
    ADD CONSTRAINT user_settings_pkey PRIMARY KEY (id);


--
-- Name: user_reports fk159q3d9mjxqdckfyr6hqvii2v; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_reports
    ADD CONSTRAINT fk159q3d9mjxqdckfyr6hqvii2v FOREIGN KEY (reported_id) REFERENCES public.user_accounts(id);


--
-- Name: notifications fk37q8khxebgd9lb12yhyesjhdf; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk37q8khxebgd9lb12yhyesjhdf FOREIGN KEY (user_id) REFERENCES public.user_accounts(id);


--
-- Name: reviews fk51q8kq0fjov01ruc4bj774gn; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT fk51q8kq0fjov01ruc4bj774gn FOREIGN KEY (reviewed_id) REFERENCES public.user_accounts(id);


--
-- Name: profiles fk6if4106cfmq51lye7ppvqu5lx; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT fk6if4106cfmq51lye7ppvqu5lx FOREIGN KEY (user_id) REFERENCES public.user_accounts(id);


--
-- Name: profile_needs fk738r4ptfsv3lxmcghsj6o2j2q; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profile_needs
    ADD CONSTRAINT fk738r4ptfsv3lxmcghsj6o2j2q FOREIGN KEY (profile_id) REFERENCES public.profiles(id);


--
-- Name: profile_offered_skills fk9n2e2xbpmr0a1vjit8ns3h1vq; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profile_offered_skills
    ADD CONSTRAINT fk9n2e2xbpmr0a1vjit8ns3h1vq FOREIGN KEY (profile_id) REFERENCES public.profiles(id);


--
-- Name: user_blocks fkay5xayaqtobh6hq1wm2x8cca7; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_blocks
    ADD CONSTRAINT fkay5xayaqtobh6hq1wm2x8cca7 FOREIGN KEY (blocked_id) REFERENCES public.user_accounts(id);


--
-- Name: user_settings fkes610eko49h1stm0mvi7qfgyu; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_settings
    ADD CONSTRAINT fkes610eko49h1stm0mvi7qfgyu FOREIGN KEY (user_id) REFERENCES public.user_accounts(id);


--
-- Name: reviews fkhcp5ghr3fq797vkx8y5jtahw4; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT fkhcp5ghr3fq797vkx8y5jtahw4 FOREIGN KEY (connection_id) REFERENCES public.connection_requests(id);


--
-- Name: connection_requests fkkknqilpjqjv8pmxbcjvbonkvc; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_requests
    ADD CONSTRAINT fkkknqilpjqjv8pmxbcjvbonkvc FOREIGN KEY (requester_id) REFERENCES public.user_accounts(id);


--
-- Name: messages fkksnpbsye2ddcqyqolu3tgwrbf; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT fkksnpbsye2ddcqyqolu3tgwrbf FOREIGN KEY (sender_id) REFERENCES public.user_accounts(id);


--
-- Name: reviews fkldjky74d6hd3fp4lgjhd9m10f; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT fkldjky74d6hd3fp4lgjhd9m10f FOREIGN KEY (reviewer_id) REFERENCES public.user_accounts(id);


--
-- Name: profile_interests fklq3dpdqs7v6fh5207ojjuyljs; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profile_interests
    ADD CONSTRAINT fklq3dpdqs7v6fh5207ojjuyljs FOREIGN KEY (profile_id) REFERENCES public.profiles(id);


--
-- Name: user_reports fkn2hx63217l11u56y7s2a6uy5r; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_reports
    ADD CONSTRAINT fkn2hx63217l11u56y7s2a6uy5r FOREIGN KEY (reporter_id) REFERENCES public.user_accounts(id);


--
-- Name: connection_requests fknc8d9aktsuysofs9937vjuf36; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_requests
    ADD CONSTRAINT fknc8d9aktsuysofs9937vjuf36 FOREIGN KEY (recipient_id) REFERENCES public.user_accounts(id);


--
-- Name: user_blocks fkpjyq0lyuvo9ebv34fw53a28ke; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_blocks
    ADD CONSTRAINT fkpjyq0lyuvo9ebv34fw53a28ke FOREIGN KEY (blocker_id) REFERENCES public.user_accounts(id);


--
-- Name: messages fkqliiv8j0nunqhy3bol1xqow9r; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT fkqliiv8j0nunqhy3bol1xqow9r FOREIGN KEY (connection_id) REFERENCES public.connection_requests(id);


--
-- PostgreSQL database dump complete
--
