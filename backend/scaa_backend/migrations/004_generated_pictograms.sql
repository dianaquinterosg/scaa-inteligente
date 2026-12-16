ALTER TABLE pictogram
ADD COLUMN generation_provider TEXT
    CHECK (generation_provider IS NULL OR (source = 'CUSTOM' AND generation_provider = 'stable-diffusion.cpp'));
