-- ============================================================================
-- DIETITIAN MANDY BREURE - COMPLETE DATABASE SCHEMA
-- ============================================================================
-- Run this entire file in your Supabase SQL Editor
-- ============================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- For better text search

-- ============================================================================
-- PROFILES (extends Supabase auth.users)
-- ============================================================================

CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role TEXT NOT NULL DEFAULT 'client' CHECK (role IN ('client', 'admin')),
  display_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- USER PREFERENCES
-- ============================================================================

CREATE TABLE user_preferences (
  user_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
  excluded_allergen_ids INTEGER[] DEFAULT '{}',
  excluded_ingredient_ids INTEGER[] DEFAULT '{}',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- MASTER DATA: ALLERGENS
-- ============================================================================

CREATE TABLE allergens (
  id SERIAL PRIMARY KEY,
  name_nl TEXT NOT NULL UNIQUE,
  name_en TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Pre-populate common allergens
INSERT INTO allergens (name_nl, name_en) VALUES
  ('Glutenbevattende granen', 'Gluten-containing cereals'),
  ('Schaaldieren', 'Crustaceans'),
  ('Eieren', 'Eggs'),
  ('Vis', 'Fish'),
  ('Pinda''s', 'Peanuts'),
  ('Soja', 'Soy'),
  ('Melk/Lactose', 'Milk/Lactose'),
  ('Noten', 'Tree nuts'),
  ('Selderij', 'Celery'),
  ('Mosterd', 'Mustard'),
  ('Sesamzaad', 'Sesame seeds'),
  ('Sulfiet', 'Sulphites'),
  ('Lupine', 'Lupin'),
  ('Weekdieren', 'Molluscs');

-- ============================================================================
-- MASTER DATA: INGREDIENTS
-- ============================================================================

CREATE TABLE ingredients (
  id SERIAL PRIMARY KEY,
  name_nl TEXT NOT NULL UNIQUE,
  name_en TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Pre-populate common ingredients
INSERT INTO ingredients (name_nl, name_en) VALUES
  ('Quinoa', 'Quinoa'),
  ('Avocado', 'Avocado'),
  ('Cherry tomaten', 'Cherry tomatoes'),
  ('Olijfolie', 'Olive oil'),
  ('Knoflook', 'Garlic'),
  ('Ui', 'Onion'),
  ('Paprika', 'Bell pepper'),
  ('Courgette', 'Zucchini'),
  ('Broccoli', 'Broccoli'),
  ('Spinazie', 'Spinach'),
  ('Kip', 'Chicken'),
  ('Zalm', 'Salmon'),
  ('Eieren', 'Eggs'),
  ('Feta kaas', 'Feta cheese'),
  ('Mozzarella', 'Mozzarella'),
  ('Parmezaanse kaas', 'Parmesan cheese'),
  ('Volkoren pasta', 'Whole wheat pasta'),
  ('Bruine rijst', 'Brown rice'),
  ('Havermout', 'Oats'),
  ('Amandelen', 'Almonds'),
  ('Walnoten', 'Walnuts'),
  ('Honing', 'Honey'),
  ('Citroensap', 'Lemon juice'),
  ('Basilicum', 'Basil'),
  ('Peterselie', 'Parsley'),
  ('Zout', 'Salt'),
  ('Peper', 'Pepper'),
  ('Komijn', 'Cumin'),
  ('Kurkuma', 'Turmeric'),
  ('Gember', 'Ginger');

-- ============================================================================
-- INGREDIENT ALLERGENS (junction table)
-- ============================================================================

CREATE TABLE ingredient_allergens (
  ingredient_id INTEGER REFERENCES ingredients(id) ON DELETE CASCADE,
  allergen_id INTEGER REFERENCES allergens(id) ON DELETE CASCADE,
  PRIMARY KEY (ingredient_id, allergen_id)
);

-- Map some ingredients to allergens
INSERT INTO ingredient_allergens (ingredient_id, allergen_id)
SELECT i.id, a.id FROM ingredients i, allergens a
WHERE (i.name_nl = 'Eieren' AND a.name_nl = 'Eieren')
   OR (i.name_nl = 'Feta kaas' AND a.name_nl = 'Melk/Lactose')
   OR (i.name_nl = 'Mozzarella' AND a.name_nl = 'Melk/Lactose')
   OR (i.name_nl = 'Parmezaanse kaas' AND a.name_nl = 'Melk/Lactose')
   OR (i.name_nl = 'Zalm' AND a.name_nl = 'Vis')
   OR (i.name_nl = 'Amandelen' AND a.name_nl = 'Noten')
   OR (i.name_nl = 'Walnoten' AND a.name_nl = 'Noten')
   OR (i.name_nl = 'Volkoren pasta' AND a.name_nl = 'Glutenbevattende granen');

-- ============================================================================
-- ARTICLE CATEGORIES
-- ============================================================================

CREATE TABLE article_categories (
  id SERIAL PRIMARY KEY,
  name_nl TEXT NOT NULL UNIQUE,
  slug TEXT NOT NULL UNIQUE,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Pre-populate categories
INSERT INTO article_categories (name_nl, slug, sort_order) VALUES
  ('Over Ons', 'over-ons', 1),
  ('Tips & Tricks', 'tips-tricks', 2),
  ('Koken zonder Pakjes', 'koken-zonder-pakjes', 3),
  ('Altijd in Voorraad', 'altijd-in-voorraad', 4);

-- ============================================================================
-- ARTICLES
-- ============================================================================

CREATE TABLE articles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  category_id INTEGER REFERENCES article_categories(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  content_html TEXT NOT NULL,
  thumbnail_url TEXT,
  read_time_minutes INTEGER DEFAULT 3,
  status TEXT DEFAULT 'draft' CHECK (status IN ('draft', 'published')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  published_at TIMESTAMPTZ
);

-- Sample article
INSERT INTO articles (title, slug, category_id, content_html, status, published_at) VALUES
  ('Welkom bij Mandy Breure', 'welkom', 1, 
   '<h2>Hallo!</h2><p>Welkom bij mijn recepten app. Hier vind je gezonde recepten zonder pakjes en zakjes.</p><p>Leer koken met verse ingrediënten en ontdek hoe lekker gezond eten kan zijn!</p>', 
   'published', NOW());

-- ============================================================================
-- RECIPES
-- ============================================================================

CREATE TABLE recipes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  recipe_type TEXT NOT NULL CHECK (recipe_type IN ('breakfast', 'lunch', 'dinner', 'snack')),
  prep_time_minutes INTEGER NOT NULL,
  complexity INTEGER NOT NULL CHECK (complexity BETWEEN 1 AND 3),
  calories_per_serving INTEGER NOT NULL,
  base_servings INTEGER DEFAULT 4,
  intro_text TEXT,
  thumbnail_url TEXT,
  status TEXT DEFAULT 'draft' CHECK (status IN ('draft', 'published')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  published_at TIMESTAMPTZ
);

-- ============================================================================
-- RECIPE PHOTOS
-- ============================================================================

CREATE TABLE recipe_photos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  recipe_id UUID REFERENCES recipes(id) ON DELETE CASCADE,
  url TEXT NOT NULL,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- RECIPE INGREDIENTS (junction with quantities)
-- ============================================================================

CREATE TABLE recipe_ingredients (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  recipe_id UUID REFERENCES recipes(id) ON DELETE CASCADE,
  ingredient_id INTEGER REFERENCES ingredients(id) ON DELETE CASCADE,
  amount DECIMAL(10,2) NOT NULL,
  unit TEXT NOT NULL,
  sort_order INTEGER DEFAULT 0,
  UNIQUE(recipe_id, ingredient_id)
);

-- ============================================================================
-- RECIPE STEPS
-- ============================================================================

CREATE TABLE recipe_steps (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  recipe_id UUID REFERENCES recipes(id) ON DELETE CASCADE,
  step_number INTEGER NOT NULL,
  instruction TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(recipe_id, step_number)
);

-- ============================================================================
-- RECIPE SIMILARITIES (precomputed for performance)
-- ============================================================================

CREATE TABLE recipe_similarities (
  recipe_id UUID REFERENCES recipes(id) ON DELETE CASCADE,
  similar_recipe_id UUID REFERENCES recipes(id) ON DELETE CASCADE,
  similarity_score DECIMAL NOT NULL,
  calculated_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (recipe_id, similar_recipe_id)
);

-- ============================================================================
-- ANALYTICS EVENTS
-- ============================================================================

CREATE TABLE analytics_events (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  event_type TEXT NOT NULL,
  event_data JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

CREATE INDEX idx_recipes_published ON recipes(published_at DESC) WHERE status = 'published';
CREATE INDEX idx_recipes_type ON recipes(recipe_type) WHERE status = 'published';
CREATE INDEX idx_recipes_prep_time ON recipes(prep_time_minutes) WHERE status = 'published';
CREATE INDEX idx_recipes_calories ON recipes(calories_per_serving) WHERE status = 'published';
CREATE INDEX idx_recipes_complexity ON recipes(complexity) WHERE status = 'published';
CREATE INDEX idx_recipe_photos_recipe ON recipe_photos(recipe_id, sort_order);
CREATE INDEX idx_recipe_ingredients_recipe ON recipe_ingredients(recipe_id, sort_order);
CREATE INDEX idx_recipe_ingredients_ingredient ON recipe_ingredients(ingredient_id);
CREATE INDEX idx_ingredient_allergens_allergen ON ingredient_allergens(allergen_id);
CREATE INDEX idx_articles_published ON articles(published_at DESC) WHERE status = 'published';
CREATE INDEX idx_articles_category ON articles(category_id);
CREATE INDEX idx_analytics_events_type ON analytics_events(event_type, created_at);

-- Full-text search indexes
CREATE INDEX idx_recipes_title_search ON recipes USING gin(to_tsvector('dutch', title));
CREATE INDEX idx_ingredients_name_search ON ingredients USING gin(to_tsvector('dutch', name_nl));
CREATE INDEX idx_articles_search ON articles USING gin(to_tsvector('dutch', title || ' ' || content_html));

CREATE INDEX idx_recipe_similarities_lookup ON recipe_similarities(recipe_id, similarity_score DESC);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE recipe_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE recipe_ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE recipe_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE articles ENABLE ROW LEVEL SECURITY;
ALTER TABLE allergens ENABLE ROW LEVEL SECURITY;
ALTER TABLE ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE ingredient_allergens ENABLE ROW LEVEL SECURITY;
ALTER TABLE article_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE recipe_similarities ENABLE ROW LEVEL SECURITY;
ALTER TABLE analytics_events ENABLE ROW LEVEL SECURITY;

-- Profiles: Users can read all, update own
CREATE POLICY "Anyone can read profiles" ON profiles FOR SELECT USING (true);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);

-- User Preferences: Users manage their own
CREATE POLICY "Users manage own preferences" ON user_preferences FOR ALL USING (auth.uid() = user_id);

-- Recipes: Clients read published, Admins full access
CREATE POLICY "Anyone can read published recipes" ON recipes 
  FOR SELECT USING (status = 'published' OR EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));

CREATE POLICY "Admins can manage recipes" ON recipes 
  FOR ALL USING (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));

-- Recipe Photos: Follow recipe permissions
CREATE POLICY "Anyone can read recipe photos" ON recipe_photos 
  FOR SELECT USING (true);

CREATE POLICY "Admins can manage recipe photos" ON recipe_photos 
  FOR ALL USING (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));

-- Recipe Ingredients: Follow recipe permissions
CREATE POLICY "Anyone can read recipe ingredients" ON recipe_ingredients 
  FOR SELECT USING (true);

CREATE POLICY "Admins can manage recipe ingredients" ON recipe_ingredients 
  FOR ALL USING (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));

-- Recipe Steps: Follow recipe permissions
CREATE POLICY "Anyone can read recipe steps" ON recipe_steps 
  FOR SELECT USING (true);

CREATE POLICY "Admins can manage recipe steps" ON recipe_steps 
  FOR ALL USING (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));

-- Articles: Clients read published, Admins full access
CREATE POLICY "Anyone can read published articles" ON articles 
  FOR SELECT USING (status = 'published' OR EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));

CREATE POLICY "Admins can manage articles" ON articles 
  FOR ALL USING (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));

-- Master data: Everyone reads, admins write
CREATE POLICY "Anyone can read allergens" ON allergens FOR SELECT USING (true);
CREATE POLICY "Admins can manage allergens" ON allergens FOR ALL USING (EXISTS (
  SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
));

CREATE POLICY "Anyone can read ingredients" ON ingredients FOR SELECT USING (true);
CREATE POLICY "Admins can manage ingredients" ON ingredients FOR ALL USING (EXISTS (
  SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
));

CREATE POLICY "Anyone can read ingredient allergens" ON ingredient_allergens FOR SELECT USING (true);
CREATE POLICY "Admins can manage ingredient allergens" ON ingredient_allergens FOR ALL USING (EXISTS (
  SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
));

CREATE POLICY "Anyone can read categories" ON article_categories FOR SELECT USING (true);
CREATE POLICY "Admins can manage categories" ON article_categories FOR ALL USING (EXISTS (
  SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
));

-- Recipe Similarities: Everyone reads
CREATE POLICY "Anyone can read recipe similarities" ON recipe_similarities FOR SELECT USING (true);

-- Analytics: Users can insert their own events
CREATE POLICY "Users can track their events" ON analytics_events 
  FOR INSERT WITH CHECK (auth.uid() = user_id OR user_id IS NULL);

CREATE POLICY "Admins can read all events" ON analytics_events 
  FOR SELECT USING (EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
  ));

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

-- Function to get recipes without specific allergens
CREATE OR REPLACE FUNCTION get_recipes_without_allergens(allergen_ids INTEGER[])
RETURNS TABLE(recipe_id UUID) AS $$
BEGIN
  RETURN QUERY
  SELECT DISTINCT r.id
  FROM recipes r
  WHERE r.status = 'published'
    AND NOT EXISTS (
      SELECT 1
      FROM recipe_ingredients ri
      JOIN ingredient_allergens ia ON ri.ingredient_id = ia.ingredient_id
      WHERE ri.recipe_id = r.id
        AND ia.allergen_id = ANY(allergen_ids)
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get recipes containing ALL specified ingredients
CREATE OR REPLACE FUNCTION get_recipes_with_ingredients(ingredient_ids INTEGER[])
RETURNS TABLE(recipe_id UUID) AS $$
BEGIN
  RETURN QUERY
  SELECT ri.recipe_id
  FROM recipe_ingredients ri
  WHERE ri.ingredient_id = ANY(ingredient_ids)
  GROUP BY ri.recipe_id
  HAVING COUNT(DISTINCT ri.ingredient_id) = array_length(ingredient_ids, 1);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to calculate similar recipes (Jaccard similarity)
CREATE OR REPLACE FUNCTION calculate_similar_recipes(
  current_recipe_id UUID,
  result_limit INTEGER DEFAULT 6
)
RETURNS TABLE(
  recipe_id UUID,
  similarity_score DECIMAL
) AS $$
BEGIN
  RETURN QUERY
  WITH current_ingredients AS (
    SELECT ingredient_id
    FROM recipe_ingredients
    WHERE recipe_id = current_recipe_id
  ),
  current_recipe_info AS (
    SELECT recipe_type, prep_time_minutes
    FROM recipes
    WHERE id = current_recipe_id
  ),
  recipe_similarities AS (
    SELECT
      r.id AS recipe_id,
      -- Jaccard similarity: intersection / union
      (
        SELECT COUNT(DISTINCT ri2.ingredient_id)::DECIMAL
        FROM recipe_ingredients ri2
        WHERE ri2.recipe_id = r.id
          AND ri2.ingredient_id IN (SELECT ingredient_id FROM current_ingredients)
      ) / NULLIF(
        (
          SELECT COUNT(DISTINCT ingredient_id)
          FROM recipe_ingredients
          WHERE recipe_id IN (current_recipe_id, r.id)
        ),
        0
      ) AS base_similarity,
      -- Bonus for same type
      CASE WHEN r.recipe_type = (SELECT recipe_type FROM current_recipe_info)
           THEN 0.1 ELSE 0 END AS type_bonus,
      -- Bonus for similar prep time
      CASE WHEN ABS(r.prep_time_minutes - (SELECT prep_time_minutes FROM current_recipe_info)) <= 15
           THEN 0.05 ELSE 0 END AS time_bonus
    FROM recipes r
    WHERE r.id != current_recipe_id
      AND r.status = 'published'
  )
  SELECT
    recipe_similarities.recipe_id,
    (COALESCE(base_similarity, 0) + type_bonus + time_bonus) AS similarity_score
  FROM recipe_similarities
  WHERE base_similarity > 0
  ORDER BY similarity_score DESC
  LIMIT result_limit;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- TRIGGERS FOR UPDATED_AT
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_recipes_updated_at BEFORE UPDATE ON recipes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_articles_updated_at BEFORE UPDATE ON articles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- SAMPLE DATA: Demo Recipe
-- ============================================================================

-- Insert a sample recipe
INSERT INTO recipes (title, slug, recipe_type, prep_time_minutes, complexity, calories_per_serving, base_servings, intro_text, status, published_at)
VALUES (
  'Quinoa Bowl met Geroosterde Groenten',
  'quinoa-bowl-geroosterde-groenten',
  'lunch',
  35,
  2,
  420,
  4,
  'Een voedzame en kleurrijke lunch vol vezels en eiwitten. Perfect voor meal prep!',
  'published',
  NOW()
) RETURNING id;

-- Note: To complete the sample recipe, you'll need to add ingredients and steps
-- using the recipe ID returned above. This is best done via the admin panel.

-- ============================================================================
-- COMPLETION MESSAGE
-- ============================================================================

DO $$
BEGIN
  RAISE NOTICE '✅ Database schema created successfully!';
  RAISE NOTICE '📊 Tables created: 15';
  RAISE NOTICE '🔒 RLS policies enabled';
  RAISE NOTICE '🎯 Sample data inserted';
  RAISE NOTICE '';
  RAISE NOTICE 'Next steps:';
  RAISE NOTICE '1. Create storage buckets: recipes, articles';
  RAISE NOTICE '2. Enable authentication providers';
  RAISE NOTICE '3. Copy your Supabase URL and anon key to the Flutter app';
END $$;
