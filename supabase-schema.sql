-- ============================================
-- 234estate — Supabase schema
-- Run this once in: Supabase Dashboard → SQL Editor → New Query
-- ============================================

create table properties (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz default now(),

  -- Core listing info
  title text not null,
  listing_type text not null check (listing_type in ('rent','sale','land','shortlet')),
  category text default 'Duplex',           -- e.g. Duplex, Apartment, Bungalow, Land, Penthouse
  featured boolean default false,
  verified boolean default false,
  verification_label text default 'Verified', -- e.g. "Verified", "C of O Verified"

  -- Location
  address text not null,
  city text not null,                        -- e.g. Lagos, Abuja, Port Harcourt, Ibadan
  state text,
  full_location text,                        -- full string used in details page breadcrumb/address

  -- Price
  price numeric not null,
  price_label text default '',               -- e.g. "/ year", "/ month", "full", "Per Plot"
  negotiable boolean default false,

  -- Specs
  bedrooms int default 0,
  bathrooms int default 0,
  sqft numeric,
  garage int default 0,
  max_guests int,

  -- Rating
  rating numeric default 0,
  review_count int default 0,

  -- Media
  cover_image text,                           -- main card thumbnail
  gallery_images text[] default '{}',         -- array of image URLs for details page gallery
  video_url text,                             -- optional YouTube/video embed URL

  -- Content
  overview text,
  amenities text[] default '{}',              -- array like '{"Air Conditioning","Borehole","CCTV"}'
  documents text[] default '{}',              -- array of available legal docs
  transaction_terms text[] default '{}',

  -- Agent
  agent_name text,
  agent_phone text,
  agent_whatsapp text,
  agent_avatar text,
  agent_rating numeric default 0,
  agent_deals int default 0,

  -- Status flags
  is_active boolean default true              -- staff can hide a listing without deleting it
);

-- Index for fast filtering on homepage (by city/listing_type)
create index idx_properties_city on properties (city);
create index idx_properties_type on properties (listing_type);
create index idx_properties_active on properties (is_active);

-- ============================================
-- Row Level Security
-- Public can READ active listings. Only authenticated
-- admin/staff users can INSERT/UPDATE/DELETE.
-- ============================================
alter table properties enable row level security;

create policy "Public can view active properties"
  on properties for select
  using (is_active = true);

create policy "Authenticated staff can insert"
  on properties for insert
  to authenticated
  with check (true);

create policy "Authenticated staff can update"
  on properties for update
  to authenticated
  using (true);

create policy "Authenticated staff can delete"
  on properties for delete
  to authenticated
  using (true);

-- ============================================
-- Inspection requests (from the "Book an Inspection" form
-- on property-details.html)
-- ============================================
create table inspection_requests (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz default now(),
  property_id uuid references properties(id) on delete set null,
  property_title text,
  full_name text not null,
  phone text not null,
  preferred_date date,
  preferred_time time,
  buyer_type text,
  payment_plan text,
  message text,
  status text default 'new' check (status in ('new','contacted','completed','cancelled'))
);

alter table inspection_requests enable row level security;

-- Anyone (including non-logged-in site visitors) can submit a request
create policy "Anyone can submit an inspection request"
  on inspection_requests for insert
  to anon, authenticated
  with check (true);

-- Only authenticated staff can view/manage requests
create policy "Staff can view inspection requests"
  on inspection_requests for select
  to authenticated
  using (true);

create policy "Staff can update inspection requests"
  on inspection_requests for update
  to authenticated
  using (true);

-- ============================================
-- Sample data (matches the cards already in index.html)
-- Replace image URLs with your own Supabase Storage URLs later.
-- ============================================
insert into properties (
  title, listing_type, category, featured, verified, verification_label,
  address, city, state, full_location,
  price, price_label,
  bedrooms, bathrooms, sqft, garage, max_guests,
  rating, review_count,
  cover_image, gallery_images,
  overview, amenities, documents, transaction_terms,
  agent_name, agent_phone, agent_whatsapp, agent_avatar, agent_rating, agent_deals
) values (
  '6-Bedroom Detached Duplex, Lekki Phase 1', 'sale', 'Duplex', true, true, 'C of O Verified',
  '15 Admiralty Way, Lekki Phase 1', 'Lagos', 'Lagos State', '15 Admiralty Way, Lekki Phase 1, Lagos State, Nigeria',
  285000000, 'Asking Price · Negotiable',
  6, 5, 4200, 3, 12,
  4.9, 312,
  'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=900&q=80',
  array[
    'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=900&q=80',
    'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=900&q=80',
    'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=900&q=80',
    'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=900&q=80'
  ],
  'This magnificent 6-bedroom detached duplex sits in one of Lekki Phase 1''s most prestigious cul-de-sacs. Built to international specifications, the property features floor-to-ceiling windows, Italian marble flooring, a chef''s kitchen, and a rooftop terrace with Atlantic views.',
  array['Air Conditioning (All Rooms)','60KVA Standby Generator','Borehole & Water Treatment','Fibre Optic Internet','Private Swimming Pool','Fitted Gym Room','CCTV & Smart Security','En-suite Bathrooms','3-Car Covered Parking','Landscaped Garden','Boys'' Quarters (BQ)','Rooftop Terrace'],
  array['Governor''s Consent (GC) – Original','Building Approval Plan – Lagos State','Survey Plan (Beacon Numbers Available)'],
  array['Inspection by appointment only','10% deposit secures property','Mortgage & instalment plan accepted'],
  'Chukwuemeka Dike', '08001234567', '2348001234567', 'https://randomuser.me/api/portraits/men/32.jpg', 4.9, 86
);
