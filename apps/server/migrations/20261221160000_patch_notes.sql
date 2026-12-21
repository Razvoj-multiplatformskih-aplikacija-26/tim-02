-- migrate:up
ALTER TABLE patches ADD COLUMN released_on date NOT NULL DEFAULT CURRENT_DATE;
ALTER TABLE patches ADD COLUMN notes jsonb NOT NULL DEFAULT '[]';
ALTER TABLE patches ALTER COLUMN released_on DROP DEFAULT;

CREATE TABLE tier_moves (
  patch_id text NOT NULL REFERENCES patches (id) ON DELETE CASCADE,
  tactic_id text NOT NULL REFERENCES tactics (id) ON DELETE CASCADE,
  from_tier text CHECK (from_tier IN ('s', 'a', 'b', 'c', 'situational')),
  to_tier text CHECK (to_tier IN ('s', 'a', 'b', 'c', 'situational')),
  moved_at timestamptz NOT NULL,
  PRIMARY KEY (patch_id, tactic_id)
);

-- migrate:down
DROP TABLE tier_moves;
ALTER TABLE patches DROP COLUMN notes;
ALTER TABLE patches DROP COLUMN released_on;
