-- ============================================================================
-- the_factory_must_grow.sql
--
-- The inherited schema. The previous developer left this behind.
-- "The factory must grow." — README.md, line 1 (and only line)
--
-- 42 tables. 3 factories. 73 machines. 847 biter attacks.
-- One developer's obsession, frozen in Postgres.
-- ============================================================================


-- ============================================================================
--  ██████  ██████  ██████  ███████
-- ██      ██    ██ ██   ██ ██
-- ██      ██    ██ ██████  █████
-- ██      ██    ██ ██   ██ ██
--  ██████  ██████  ██   ██ ███████
--
-- Core tables: items, recipes, factories, machines.
-- These are the tables we'll actively work with during the demo.
-- ============================================================================


-- Items: raw resources, smelted materials, intermediates, products, science
CREATE TABLE item (
                      id          BIGSERIAL PRIMARY KEY,
                      name        VARCHAR(255) NOT NULL UNIQUE,
                      category    VARCHAR(50)  NOT NULL,  -- RAW, SMELTED, INTERMEDIATE, PRODUCT, SCIENCE
                      stack_size  INT          NOT NULL DEFAULT 100,
                      icon_name   VARCHAR(100)
);

-- Recipes: how items are crafted
CREATE TABLE recipe (
                        id              BIGSERIAL PRIMARY KEY,
                        name            VARCHAR(255)  NOT NULL UNIQUE,
                        crafting_time   NUMERIC(6, 2) NOT NULL,  -- seconds per craft
                        result_item_id  BIGINT        NOT NULL REFERENCES item (id),
                        result_count    INT           NOT NULL DEFAULT 1,
                        machine_type    VARCHAR(100)  NOT NULL DEFAULT 'assembling-machine'
);

-- Recipe ingredients: what a recipe consumes (many-to-many with quantity)
CREATE TABLE recipe_ingredient (
                                   recipe_id BIGINT NOT NULL REFERENCES recipe (id),
                                   item_id   BIGINT NOT NULL REFERENCES item (id),
                                   quantity  INT    NOT NULL,
                                   PRIMARY KEY (recipe_id, item_id)
);

-- Factories: named bases/outposts on the map
CREATE TABLE factory (
                         id               BIGSERIAL PRIMARY KEY,
                         name             VARCHAR(255)  NOT NULL,
                         description      TEXT,
                         map_x            INT           NOT NULL DEFAULT 0,
                         map_y            INT           NOT NULL DEFAULT 0,
                         pollution_rating NUMERIC(8, 2) NOT NULL DEFAULT 0,
                         power_budget_kw  INT           NOT NULL DEFAULT 0
);

-- Machines: assemblers, furnaces, etc. belonging to a factory
CREATE TABLE machine (
                         id                 BIGSERIAL PRIMARY KEY,
                         factory_id         BIGINT        NOT NULL REFERENCES factory (id),
                         machine_type       VARCHAR(100)  NOT NULL,
                         tier               INT           NOT NULL DEFAULT 1,
                         crafting_speed     NUMERIC(4, 2) NOT NULL DEFAULT 1.00,
                         assigned_recipe_id BIGINT REFERENCES recipe (id)
);


-- ============================================================================
-- ██████  ██       █████  ██    ██ ███████ ██████
-- ██   ██ ██      ██   ██  ██  ██  ██      ██   ██
-- ██████  ██      ███████   ████   █████   ██████
-- ██      ██      ██   ██    ██    ██      ██   ██
-- ██      ███████ ██   ██    ██    ███████ ██   ██
--
-- Players and operations: who manages what.
-- ============================================================================


CREATE TABLE player (
                        id         BIGSERIAL PRIMARY KEY,
                        username   VARCHAR(100) NOT NULL UNIQUE,
                        email      VARCHAR(255),
                        role       VARCHAR(50)  NOT NULL DEFAULT 'ENGINEER',
                        joined_at  TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE TABLE factory_assignment (
                                    id          BIGSERIAL PRIMARY KEY,
                                    player_id   BIGINT      NOT NULL REFERENCES player (id),
                                    factory_id  BIGINT      NOT NULL REFERENCES factory (id),
                                    role        VARCHAR(50) NOT NULL DEFAULT 'OPERATOR',
                                    assigned_at TIMESTAMP   NOT NULL DEFAULT NOW(),
                                    UNIQUE (player_id, factory_id)
);

CREATE TABLE player_inventory (
                                  id        BIGSERIAL PRIMARY KEY,
                                  player_id BIGINT NOT NULL REFERENCES player (id),
                                  item_id   BIGINT NOT NULL REFERENCES item (id),
                                  quantity  INT    NOT NULL DEFAULT 0,
                                  UNIQUE (player_id, item_id)
);

CREATE TABLE activity_log (
                              id          BIGSERIAL PRIMARY KEY,
                              player_id   BIGINT       REFERENCES player (id),
                              factory_id  BIGINT       REFERENCES factory (id),
                              action      VARCHAR(100) NOT NULL,
                              detail      TEXT,
                              occurred_at TIMESTAMP    NOT NULL DEFAULT NOW()
);


-- ============================================================================
-- ███    ███  █████  ██████
-- ████  ████ ██   ██ ██   ██
-- ██ ████ ██ ███████ ██████
-- ██  ██  ██ ██   ██ ██
-- ██      ██ ██   ██ ██
--
-- Map, resources, and environment.
-- ============================================================================


CREATE TABLE terrain_type (
                              id   BIGSERIAL PRIMARY KEY,
                              name VARCHAR(100) NOT NULL UNIQUE,
                              movement_speed_modifier NUMERIC(3, 2) NOT NULL DEFAULT 1.00,
                              buildable               BOOLEAN       NOT NULL DEFAULT TRUE
);

CREATE TABLE map_region (
                            id              BIGSERIAL PRIMARY KEY,
                            name            VARCHAR(255) NOT NULL,
                            center_x        INT          NOT NULL,
                            center_y        INT          NOT NULL,
                            radius          INT          NOT NULL DEFAULT 100,
                            terrain_type_id BIGINT       REFERENCES terrain_type (id),
                            discovered      BOOLEAN      NOT NULL DEFAULT FALSE
);

CREATE TABLE resource_deposit (
                                  id              BIGSERIAL PRIMARY KEY,
                                  map_region_id   BIGINT        NOT NULL REFERENCES map_region (id),
                                  item_id         BIGINT        NOT NULL REFERENCES item (id),
                                  center_x        INT           NOT NULL,
                                  center_y        INT           NOT NULL,
                                  estimated_yield NUMERIC(12, 2) NOT NULL,
                                  richness        VARCHAR(50)   NOT NULL DEFAULT 'NORMAL'
);

CREATE TABLE biter_nest (
                            id            BIGSERIAL PRIMARY KEY,
                            map_region_id BIGINT      NOT NULL REFERENCES map_region (id),
                            nest_type     VARCHAR(50) NOT NULL DEFAULT 'SMALL',
                            center_x      INT         NOT NULL,
                            center_y      INT         NOT NULL,
                            estimated_pop INT         NOT NULL DEFAULT 20,
                            destroyed     BOOLEAN     NOT NULL DEFAULT FALSE
);

CREATE TABLE pollution_zone (
                                id            BIGSERIAL PRIMARY KEY,
                                factory_id    BIGINT        NOT NULL REFERENCES factory (id),
                                map_region_id BIGINT        REFERENCES map_region (id),
                                radius_chunks INT           NOT NULL DEFAULT 5,
                                intensity     NUMERIC(8, 2) NOT NULL DEFAULT 0,
                                last_measured TIMESTAMP     NOT NULL DEFAULT NOW()
);


-- ============================================================================
-- ██████   ██████  ██     ██ ███████ ██████
-- ██   ██ ██    ██ ██     ██ ██      ██   ██
-- ██████  ██    ██ ██  █  ██ █████   ██████
-- ██      ██    ██ ██ ███ ██ ██      ██   ██
-- ██       ██████   ███ ███  ███████ ██   ██
--
-- Power generation and distribution.
-- ============================================================================


CREATE TABLE power_source (
                              id           BIGSERIAL PRIMARY KEY,
                              factory_id   BIGINT        NOT NULL REFERENCES factory (id),
                              source_type  VARCHAR(100)  NOT NULL,
                              output_kw    INT           NOT NULL,
                              count        INT           NOT NULL DEFAULT 1,
                              efficiency   NUMERIC(4, 2) NOT NULL DEFAULT 1.00,
                              installed_at TIMESTAMP     NOT NULL DEFAULT NOW()
);

CREATE TABLE power_pole (
                            id              BIGSERIAL PRIMARY KEY,
                            factory_id      BIGINT       NOT NULL REFERENCES factory (id),
                            pole_type       VARCHAR(100) NOT NULL,
                            pos_x           INT          NOT NULL,
                            pos_y           INT          NOT NULL,
                            coverage_radius INT          NOT NULL DEFAULT 5
);

CREATE TABLE power_connection (
                                  id           BIGSERIAL PRIMARY KEY,
                                  from_pole_id BIGINT      NOT NULL REFERENCES power_pole (id),
                                  to_pole_id   BIGINT      NOT NULL REFERENCES power_pole (id),
                                  wire_type    VARCHAR(50) NOT NULL DEFAULT 'copper',
                                  CHECK (from_pole_id <> to_pole_id)
);

CREATE TABLE power_consumption_log (
                                       id             BIGSERIAL PRIMARY KEY,
                                       factory_id     BIGINT        NOT NULL REFERENCES factory (id),
                                       measured_at    TIMESTAMP     NOT NULL DEFAULT NOW(),
                                       consumption_kw INT           NOT NULL,
                                       production_kw  INT           NOT NULL,
                                       satisfaction   NUMERIC(5, 2) NOT NULL DEFAULT 100.00
);


-- ============================================================================
-- ██       ██████   ██████  ██ ███████ ████████ ██  ██████ ███████
-- ██      ██    ██ ██       ██ ██         ██    ██ ██      ██
-- ██      ██    ██ ██   ███ ██ ███████    ██    ██ ██      ███████
-- ██      ██    ██ ██    ██ ██      ██    ██    ██ ██           ██
-- ███████  ██████   ██████  ██ ███████    ██    ██  ██████ ███████
--
-- Transport belts, trains, and logistics robots.
-- ============================================================================


CREATE TABLE transport_network (
                                   id                 BIGSERIAL PRIMARY KEY,
                                   factory_id         BIGINT       NOT NULL REFERENCES factory (id),
                                   name               VARCHAR(255) NOT NULL,
                                   belt_tier          INT          NOT NULL DEFAULT 1,
                                   total_length_tiles INT          NOT NULL DEFAULT 0
);

CREATE TABLE transport_route (
                                 id                   BIGSERIAL PRIMARY KEY,
                                 transport_network_id BIGINT        NOT NULL REFERENCES transport_network (id),
                                 item_id              BIGINT        REFERENCES item (id),
                                 from_label           VARCHAR(255)  NOT NULL,
                                 to_label             VARCHAR(255)  NOT NULL,
                                 throughput_per_sec   NUMERIC(6, 2) NOT NULL DEFAULT 0,
                                 saturated            BOOLEAN       NOT NULL DEFAULT FALSE
);

CREATE TABLE train_station (
                               id         BIGSERIAL PRIMARY KEY,
                               factory_id BIGINT       NOT NULL REFERENCES factory (id),
                               name       VARCHAR(255) NOT NULL,
                               pos_x      INT          NOT NULL,
                               pos_y      INT          NOT NULL,
                               is_loading BOOLEAN      NOT NULL DEFAULT TRUE,
                               enabled    BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE train_schedule (
                                id                 BIGSERIAL PRIMARY KEY,
                                train_name         VARCHAR(255) NOT NULL,
                                origin_station_id  BIGINT       NOT NULL REFERENCES train_station (id),
                                dest_station_id    BIGINT       NOT NULL REFERENCES train_station (id),
                                locomotive_count   INT          NOT NULL DEFAULT 1,
                                wagon_count        INT          NOT NULL DEFAULT 4,
                                round_trip_seconds INT,
                                active             BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE train_cargo_manifest (
                                      id                BIGSERIAL PRIMARY KEY,
                                      train_schedule_id BIGINT NOT NULL REFERENCES train_schedule (id),
                                      item_id           BIGINT NOT NULL REFERENCES item (id),
                                      target_quantity   INT    NOT NULL,
                                      actual_quantity   INT    NOT NULL DEFAULT 0
);

CREATE TABLE logistic_robot_port (
                                     id              BIGSERIAL PRIMARY KEY,
                                     factory_id      BIGINT NOT NULL REFERENCES factory (id),
                                     pos_x           INT    NOT NULL,
                                     pos_y           INT    NOT NULL,
                                     robot_count     INT    NOT NULL DEFAULT 0,
                                     charge_slots    INT    NOT NULL DEFAULT 4,
                                     coverage_radius INT    NOT NULL DEFAULT 25
);


-- ============================================================================
-- ██████  ███████ ███████ ███████  █████  ██████   ██████ ██   ██
-- ██   ██ ██      ██      ██      ██   ██ ██   ██ ██      ██   ██
-- ██████  █████   ███████ █████   ███████ ██████  ██      ███████
-- ██   ██ ██           ██ ██      ██   ██ ██   ██ ██      ██   ██
-- ██   ██ ███████ ███████ ███████ ██   ██ ██   ██  ██████ ██   ██
--
-- Technology tree and research.
-- ============================================================================


CREATE TABLE technology (
                            id            BIGSERIAL PRIMARY KEY,
                            name          VARCHAR(255)  NOT NULL UNIQUE,
                            description   TEXT,
                            tier          INT           NOT NULL DEFAULT 1,
                            research_time NUMERIC(8, 2) NOT NULL,
                            researched    BOOLEAN       NOT NULL DEFAULT FALSE,
                            researched_at TIMESTAMP
);

CREATE TABLE technology_prerequisite (
                                         technology_id   BIGINT NOT NULL REFERENCES technology (id),
                                         prerequisite_id BIGINT NOT NULL REFERENCES technology (id),
                                         PRIMARY KEY (technology_id, prerequisite_id),
                                         CHECK (technology_id <> prerequisite_id)
);

CREATE TABLE technology_unlock (
                                   id            BIGSERIAL PRIMARY KEY,
                                   technology_id BIGINT NOT NULL REFERENCES technology (id),
                                   recipe_id     BIGINT NOT NULL REFERENCES recipe (id),
                                   UNIQUE (technology_id, recipe_id)
);

CREATE TABLE science_pack_requirement (
                                          id            BIGSERIAL PRIMARY KEY,
                                          technology_id BIGINT NOT NULL REFERENCES technology (id),
                                          item_id       BIGINT NOT NULL REFERENCES item (id),
                                          quantity      INT    NOT NULL,
                                          UNIQUE (technology_id, item_id)
);


-- ============================================================================
--  ██████  ██████  ███    ███ ██████   █████  ████████
-- ██      ██    ██ ████  ████ ██   ██ ██   ██    ██
-- ██      ██    ██ ██ ████ ██ ██████  ███████    ██
-- ██      ██    ██ ██  ██  ██ ██   ██ ██   ██    ██
--  ██████  ██████  ██      ██ ██████  ██   ██    ██
--
-- Defensive structures and biter attack history.
-- ============================================================================


CREATE TABLE defensive_wall (
                                id             BIGSERIAL PRIMARY KEY,
                                factory_id     BIGINT       NOT NULL REFERENCES factory (id),
                                wall_type      VARCHAR(100) NOT NULL DEFAULT 'stone-wall',
                                segments       INT          NOT NULL DEFAULT 0,
                                perimeter_side VARCHAR(20)  NOT NULL DEFAULT 'NORTH'
);

CREATE TABLE turret (
                        id          BIGSERIAL PRIMARY KEY,
                        factory_id  BIGINT       NOT NULL REFERENCES factory (id),
                        turret_type VARCHAR(100) NOT NULL,
                        pos_x       INT          NOT NULL,
                        pos_y       INT          NOT NULL,
                        kills       INT          NOT NULL DEFAULT 0,
                        operational BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE turret_ammunition (
                                   id       BIGSERIAL PRIMARY KEY,
                                   turret_id BIGINT NOT NULL REFERENCES turret (id),
                                   item_id   BIGINT NOT NULL REFERENCES item (id),
                                   loaded    INT    NOT NULL DEFAULT 0,
                                   capacity  INT    NOT NULL DEFAULT 200
);

CREATE TABLE attack_log (
                            id            BIGSERIAL PRIMARY KEY,
                            factory_id    BIGINT        NOT NULL REFERENCES factory (id),
                            attacked_at   TIMESTAMP     NOT NULL,
                            biter_count   INT           NOT NULL DEFAULT 0,
                            spitter_count INT           NOT NULL DEFAULT 0,
                            damage_dealt  NUMERIC(8, 2) NOT NULL DEFAULT 0,
                            walls_broken  INT           NOT NULL DEFAULT 0,
                            repelled      BOOLEAN       NOT NULL DEFAULT TRUE,
                            duration_sec  INT           NOT NULL DEFAULT 0
);


-- ============================================================================
-- ██████  ██      ██    ██ ███████ ██████  ██████  ██ ███    ██ ████████
-- ██   ██ ██      ██    ██ ██      ██   ██ ██   ██ ██ ████   ██    ██
-- ██████  ██      ██    ██ █████   ██████  ██████  ██ ██ ██  ██    ██
-- ██   ██ ██      ██    ██ ██      ██      ██   ██ ██ ██  ██ ██    ██
-- ██████  ███████  ██████  ███████ ██      ██   ██ ██ ██   ████    ██
--
-- Saved factory designs.
-- ============================================================================


CREATE TABLE blueprint_book (
                                id          BIGSERIAL PRIMARY KEY,
                                name        VARCHAR(255) NOT NULL,
                                description TEXT,
                                created_by  BIGINT       REFERENCES player (id),
                                created_at  TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE TABLE blueprint (
                           id                BIGSERIAL PRIMARY KEY,
                           name              VARCHAR(255) NOT NULL,
                           description       TEXT,
                           blueprint_book_id BIGINT    REFERENCES blueprint_book (id),
                           created_by        BIGINT    REFERENCES player (id),
                           width_tiles       INT       NOT NULL DEFAULT 0,
                           height_tiles      INT       NOT NULL DEFAULT 0,
                           created_at        TIMESTAMP NOT NULL DEFAULT NOW(),
                           last_used_at      TIMESTAMP
);

CREATE TABLE blueprint_entity (
                                  id           BIGSERIAL PRIMARY KEY,
                                  blueprint_id BIGINT       NOT NULL REFERENCES blueprint (id),
                                  entity_type  VARCHAR(100) NOT NULL,
                                  item_id      BIGINT       REFERENCES item (id),
                                  relative_x   INT          NOT NULL DEFAULT 0,
                                  relative_y   INT          NOT NULL DEFAULT 0,
                                  direction    INT          NOT NULL DEFAULT 0
);

CREATE TABLE blueprint_tag (
                               id           BIGSERIAL PRIMARY KEY,
                               blueprint_id BIGINT       NOT NULL REFERENCES blueprint (id),
                               tag          VARCHAR(100) NOT NULL
);


-- ============================================================================
--  █████  ██      ███████ ██████  ████████ ███████
-- ██   ██ ██      ██      ██   ██    ██    ██
-- ███████ ██      █████   ██████     ██    ███████
-- ██   ██ ██      ██      ██   ██    ██         ██
-- ██   ██ ███████ ███████ ██   ██    ██    ███████
--
-- Monitoring and alerting.
-- ============================================================================


CREATE TABLE alert_rule (
                            id        BIGSERIAL PRIMARY KEY,
                            factory_id BIGINT        NOT NULL REFERENCES factory (id),
                            metric     VARCHAR(100)  NOT NULL,
                            operator   VARCHAR(10)   NOT NULL DEFAULT 'LT',
                            threshold  NUMERIC(10, 2) NOT NULL,
                            enabled    BOOLEAN       NOT NULL DEFAULT TRUE
);

CREATE TABLE factory_alert (
                               id            BIGSERIAL PRIMARY KEY,
                               factory_id    BIGINT       NOT NULL REFERENCES factory (id),
                               alert_rule_id BIGINT       REFERENCES alert_rule (id),
                               machine_id    BIGINT       REFERENCES machine (id),
                               severity      VARCHAR(20)  NOT NULL DEFAULT 'WARNING',
                               title         VARCHAR(255) NOT NULL,
                               detail        TEXT,
                               triggered_at  TIMESTAMP    NOT NULL DEFAULT NOW(),
                               resolved_at   TIMESTAMP
);

CREATE TABLE alert_acknowledgment (
                                      id               BIGSERIAL PRIMARY KEY,
                                      factory_alert_id BIGINT    NOT NULL REFERENCES factory_alert (id),
                                      player_id        BIGINT    NOT NULL REFERENCES player (id),
                                      acknowledged_at  TIMESTAMP NOT NULL DEFAULT NOW(),
                                      note             TEXT
);


-- ============================================================================
-- ███    ███  ██████  ██████  ██    ██ ██      ███████ ███████
-- ████  ████ ██    ██ ██   ██ ██    ██ ██      ██      ██
-- ██ ████ ██ ██    ██ ██   ██ ██    ██ ██      █████   ███████
-- ██  ██  ██ ██    ██ ██   ██ ██    ██ ██      ██           ██
-- ██      ██  ██████  ██████   ██████  ███████ ███████ ███████
--
-- Machine modules: speed, productivity, efficiency.
-- ============================================================================


CREATE TABLE module_type (
                             id                 BIGSERIAL PRIMARY KEY,
                             name               VARCHAR(255)  NOT NULL UNIQUE,
                             category           VARCHAR(50)   NOT NULL,
                             tier               INT           NOT NULL DEFAULT 1,
                             speed_bonus        NUMERIC(4, 2) NOT NULL DEFAULT 0,
                             productivity_bonus NUMERIC(4, 2) NOT NULL DEFAULT 0,
                             energy_penalty     NUMERIC(4, 2) NOT NULL DEFAULT 0,
                             pollution_penalty  NUMERIC(4, 2) NOT NULL DEFAULT 0
);

CREATE TABLE machine_module (
                                id             BIGSERIAL PRIMARY KEY,
                                machine_id     BIGINT NOT NULL REFERENCES machine (id),
                                module_type_id BIGINT NOT NULL REFERENCES module_type (id),
                                slot_index     INT    NOT NULL DEFAULT 0
);


-- ============================================================================
-- ============================================================================
--
-- ███████ ███████ ███████ ██████      ██████   █████  ████████  █████
-- ██      ██      ██      ██   ██     ██   ██ ██   ██    ██    ██   ██
-- ███████ █████   █████   ██   ██     ██   ██ ███████    ██    ███████
--      ██ ██      ██      ██   ██     ██   ██ ██   ██    ██    ██   ██
-- ███████ ███████ ███████ ██████      ██████  ██   ██    ██    ██   ██
--
-- ============================================================================
-- ============================================================================


-- ============================================================================
-- CORE: ITEMS (15 items across the production chain)
-- ============================================================================

INSERT INTO item (id, name, category, stack_size, icon_name) VALUES
                                                                 ( 1, 'Iron Ore',               'RAW',          50, 'iron-ore'),
                                                                 ( 2, 'Copper Ore',             'RAW',          50, 'copper-ore'),
                                                                 ( 3, 'Coal',                   'RAW',          50, 'coal'),
                                                                 ( 4, 'Stone',                  'RAW',          50, 'stone'),
                                                                 ( 5, 'Iron Plate',             'SMELTED',     100, 'iron-plate'),
                                                                 ( 6, 'Copper Plate',           'SMELTED',     100, 'copper-plate'),
                                                                 ( 7, 'Stone Brick',            'SMELTED',     100, 'stone-brick'),
                                                                 ( 8, 'Iron Gear Wheel',        'INTERMEDIATE',100, 'iron-gear-wheel'),
                                                                 ( 9, 'Copper Wire',            'INTERMEDIATE',200, 'copper-cable'),
                                                                 (10, 'Electronic Circuit',     'INTERMEDIATE',200, 'electronic-circuit'),
                                                                 (11, 'Firearm Magazine',       'PRODUCT',     200, 'firearm-magazine'),
                                                                 (12, 'Transport Belt',         'PRODUCT',     100, 'transport-belt'),
                                                                 (13, 'Inserter',               'PRODUCT',      50, 'inserter'),
                                                                 (14, 'Automation Science Pack','SCIENCE',      200, 'automation-science-pack'),
                                                                 (15, 'Logistic Science Pack',  'SCIENCE',      200, 'logistic-science-pack');


-- ============================================================================
-- CORE: RECIPES (11 recipes)
-- ============================================================================

INSERT INTO recipe (id, name, crafting_time, result_item_id, result_count, machine_type) VALUES
                                                                                             ( 1, 'Iron Plate Smelting',    3.20,  5, 1, 'furnace'),
                                                                                             ( 2, 'Copper Plate Smelting',  3.20,  6, 1, 'furnace'),
                                                                                             ( 3, 'Stone Brick Smelting',   3.20,  7, 1, 'furnace'),
                                                                                             ( 4, 'Iron Gear Wheel',        0.50,  8, 1, 'assembling-machine'),
                                                                                             ( 5, 'Copper Wire',            0.50,  9, 1, 'assembling-machine'),
                                                                                             -- !! BUG: result_count should be 2, not 1 !!
                                                                                             -- The previous developer entered this wrong.
                                                                                             -- Discovered in Act 2 when the production calculator
                                                                                             -- says we need 18 copper wire assemblers instead of 9.
                                                                                             ( 6, 'Electronic Circuit',     0.50, 10, 1, 'assembling-machine'),
                                                                                             ( 7, 'Firearm Magazine',       1.00, 11, 1, 'assembling-machine'),
                                                                                             ( 8, 'Transport Belt',         0.50, 12, 2, 'assembling-machine'),
                                                                                             ( 9, 'Inserter',               0.50, 13, 1, 'assembling-machine'),
                                                                                             (10, 'Automation Science Pack',5.00, 14, 1, 'assembling-machine'),
                                                                                             (11, 'Logistic Science Pack',  6.00, 15, 1, 'assembling-machine');


-- ============================================================================
-- CORE: RECIPE INGREDIENTS
-- ============================================================================

INSERT INTO recipe_ingredient (recipe_id, item_id, quantity) VALUES
                                                                 (1, 1, 1),             -- Iron Plate: 1 Iron Ore
                                                                 (2, 2, 1),             -- Copper Plate: 1 Copper Ore
                                                                 (3, 4, 2),             -- Stone Brick: 2 Stone
                                                                 (4, 5, 2),             -- Iron Gear: 2 Iron Plate
                                                                 (5, 6, 1),             -- Copper Wire: 1 Copper Plate
                                                                 (6, 5, 1), (6, 9, 3), -- Electronic Circuit: 1 Iron Plate + 3 Copper Wire
                                                                 (7, 5, 4),             -- Firearm Magazine: 4 Iron Plate
                                                                 (8, 8, 1), (8, 5, 1), -- Transport Belt: 1 Iron Gear + 1 Iron Plate
                                                                 (9,10, 1), (9, 8, 1), (9, 5, 1),  -- Inserter: 1 Circuit + 1 Gear + 1 Iron Plate
                                                                 (10, 8, 1), (10, 6, 1),           -- Red Science: 1 Gear + 1 Copper Plate
                                                                 (11,12, 1), (11,13, 1);           -- Green Science: 1 Belt + 1 Inserter


-- ============================================================================
-- CORE: FACTORIES
-- ============================================================================

INSERT INTO factory (id, name, description, map_x, map_y, pollution_rating, power_budget_kw) VALUES
                                                                                                 (1, 'Main Bus Alpha',
                                                                                                  'The primary base. Centralized bus design feeding all production lines. '
                                                                                                      'Established during the initial landing. Needs optimization.',
                                                                                                  0, 0, 847.50, 15000),
                                                                                                 (2, 'Iron Outpost #7',
                                                                                                  'Remote mining and smelting outpost. Iron and copper only. '
                                                                                                      'Clean and efficient... mostly.',
                                                                                                  150, -80, 120.00, 2400),
                                                                                                 (3, 'The Spaghetti Factory',
                                                                                                  'We don''t talk about this one. Someone built it during a night shift. '
                                                                                                      'It works. Nobody knows how. Do not touch.',
                                                                                                  -200, 45, 1250.75, 8000);


-- ============================================================================
-- CORE: MACHINES — Main Bus Alpha (Factory 1)   [50 machines]
--
-- Deliberate problems:
--   1. Copper wire: only 12 assemblers (bottleneck)
--   2. Two idle assemblers (no recipe, wasting power)
--   3. One rogue furnace making stone bricks nobody needs
--   4. Red science uses tier 2, everything else tier 1
-- ============================================================================

-- Copper Wire: 12x tier-1 assemblers (THE bottleneck)
INSERT INTO machine (factory_id, machine_type, tier, crafting_speed, assigned_recipe_id) VALUES
                                                                                             (1, 'assembling-machine', 1, 0.50, 5), (1, 'assembling-machine', 1, 0.50, 5),
                                                                                             (1, 'assembling-machine', 1, 0.50, 5), (1, 'assembling-machine', 1, 0.50, 5),
                                                                                             (1, 'assembling-machine', 1, 0.50, 5), (1, 'assembling-machine', 1, 0.50, 5),
                                                                                             (1, 'assembling-machine', 1, 0.50, 5), (1, 'assembling-machine', 1, 0.50, 5),
                                                                                             (1, 'assembling-machine', 1, 0.50, 5), (1, 'assembling-machine', 1, 0.50, 5),
                                                                                             (1, 'assembling-machine', 1, 0.50, 5), (1, 'assembling-machine', 1, 0.50, 5);

-- Green Circuit: 8x tier-1
INSERT INTO machine (factory_id, machine_type, tier, crafting_speed, assigned_recipe_id) VALUES
                                                                                             (1, 'assembling-machine', 1, 0.50, 6), (1, 'assembling-machine', 1, 0.50, 6),
                                                                                             (1, 'assembling-machine', 1, 0.50, 6), (1, 'assembling-machine', 1, 0.50, 6),
                                                                                             (1, 'assembling-machine', 1, 0.50, 6), (1, 'assembling-machine', 1, 0.50, 6),
                                                                                             (1, 'assembling-machine', 1, 0.50, 6), (1, 'assembling-machine', 1, 0.50, 6);

-- Iron Gear: 6x tier-1
INSERT INTO machine (factory_id, machine_type, tier, crafting_speed, assigned_recipe_id) VALUES
                                                                                             (1, 'assembling-machine', 1, 0.50, 4), (1, 'assembling-machine', 1, 0.50, 4),
                                                                                             (1, 'assembling-machine', 1, 0.50, 4), (1, 'assembling-machine', 1, 0.50, 4),
                                                                                             (1, 'assembling-machine', 1, 0.50, 4), (1, 'assembling-machine', 1, 0.50, 4);


-- Transport Belt: 2x tier-1
INSERT INTO machine (factory_id, machine_type, tier, crafting_speed, assigned_recipe_id) VALUES
                                                                                             (1, 'assembling-machine', 1, 0.50, 8), (1, 'assembling-machine', 1, 0.50, 8);



-- ============================================================================
-- CORE: MACHINES — Iron Outpost #7 (Factory 2)   [8 machines]
--
-- Deliberate problem: 2 assemblers for green circuits but NO copper wire
-- supply. These machines can never run. The AI discovers this.
-- ============================================================================

INSERT INTO machine (factory_id, machine_type, tier, crafting_speed, assigned_recipe_id) VALUES
                                                                                             (2, 'furnace', 1, 1.00, 1), (2, 'furnace', 1, 1.00, 1),
                                                                                             (2, 'furnace', 1, 1.00, 1), (2, 'furnace', 1, 1.00, 1),
                                                                                             (2, 'furnace', 1, 1.00, 2), (2, 'furnace', 1, 1.00, 2),
                                                                                             -- ORPHANED green circuit assemblers
                                                                                             (2, 'assembling-machine', 1, 0.50, 6), (2, 'assembling-machine', 1, 0.50, 6);


-- ============================================================================
-- CORE: MACHINES — The Spaghetti Factory (Factory 3)   [15 machines]
-- Pure chaos. Mixed tiers, idle machines, unsolicited ammo production.
-- ============================================================================

INSERT INTO machine (factory_id, machine_type, tier, crafting_speed, assigned_recipe_id) VALUES
                                                                                             -- Iron Gear: mixed tiers (why?!)
                                                                                             (3, 'assembling-machine', 1, 0.50, 4), (3, 'assembling-machine', 1, 0.50, 4),
                                                                                             (3, 'assembling-machine', 1, 0.50, 4), (3, 'assembling-machine', 2, 0.75, 4),
                                                                                             (3, 'assembling-machine', 2, 0.75, 4),
                                                                                             -- Copper Wire: 2x
                                                                                             (3, 'assembling-machine', 1, 0.50, 5), (3, 'assembling-machine', 1, 0.50, 5),
                                                                                             -- Green Circuit: just one
                                                                                             (3, 'assembling-machine', 1, 0.50, 6),
                                                                                             -- Firearm Magazine: nobody asked for ammo here
                                                                                             (3, 'assembling-machine', 1, 0.50, 7),
                                                                                             -- IDLE
                                                                                             (3, 'assembling-machine', 1, 0.50, NULL), (3, 'assembling-machine', 1, 0.50, NULL),
                                                                                             -- Furnaces
                                                                                             (3, 'furnace', 1, 1.00, 1), (3, 'furnace', 1, 1.00, 1),
                                                                                             (3, 'furnace', 1, 1.00, 2),
                                                                                             (3, 'furnace', 1, 1.00, 3);


-- ============================================================================
-- PLAYERS & OPERATIONS
-- ============================================================================

INSERT INTO player (id, username, email, role, joined_at) VALUES
                                                              (1, 'engineer_steve',  'steve@nautilus-automation.com',  'ENGINEER', '2024-01-15 08:00:00'),
                                                              (2, 'planner_alice',   'alice@nautilus-automation.com',  'PLANNER',  '2024-02-01 09:30:00'),
                                                              (3, 'admin_bob',       'bob@nautilus-automation.com',    'ADMIN',    '2023-11-20 07:00:00'),
                                                              (4, 'intern_charlie',  'charlie@nautilus-automation.com','ENGINEER', '2024-06-01 10:00:00');

INSERT INTO factory_assignment (player_id, factory_id, role, assigned_at) VALUES
                                                                              (1, 1, 'OPERATOR', '2024-01-15 08:00:00'),
                                                                              (1, 2, 'OWNER',    '2024-03-10 14:00:00'),
                                                                              (2, 1, 'OBSERVER', '2024-02-01 09:30:00'),
                                                                              (3, 1, 'OWNER',    '2023-11-20 07:00:00'),
                                                                              (3, 2, 'OWNER',    '2023-11-20 07:00:00'),
                                                                              (3, 3, 'OWNER',    '2023-11-20 07:00:00'),
                                                                              (4, 3, 'OPERATOR', '2024-06-01 10:00:00');
-- Charlie the intern operates The Spaghetti Factory. That explains a lot.

INSERT INTO player_inventory (player_id, item_id, quantity) VALUES
                                                                (1,  5, 200), (1,  6, 150), (1, 10,  80),   -- Steve
                                                                (2,  5,  50),                                  -- Alice travels light
                                                                (3,  5, 999), (3,  6, 999), (3,  8, 500),    -- Bob hoards everything
                                                                (3, 10, 400), (3, 14, 200),
                                                                (4, 11,  10);                                  -- Charlie only has ammo


-- ============================================================================
-- MAP & ENVIRONMENT
-- ============================================================================

INSERT INTO terrain_type (id, name, movement_speed_modifier, buildable) VALUES
                                                                            (1, 'grass',    1.00, TRUE),
                                                                            (2, 'sand',     0.90, TRUE),
                                                                            (3, 'dirt',     0.95, TRUE),
                                                                            (4, 'water',    0.00, FALSE),
                                                                            (5, 'concrete', 1.40, TRUE);

INSERT INTO map_region (id, name, center_x, center_y, radius, terrain_type_id, discovered) VALUES
                                                                                               (1, 'Spawn Plains',         0,    0,  200, 1, TRUE),
                                                                                               (2, 'Eastern Iron Fields',  150, -80, 120, 3, TRUE),
                                                                                               (3, 'Western Marshes',     -200,  45, 150, 2, TRUE),
                                                                                               (4, 'Northern Wastes',       0,  400, 300, 2, FALSE),
                                                                                               (5, 'Lake Nauvis',          80,  120,  60, 4, TRUE),
                                                                                               (6, 'Southern Copper Ridge',-100,-200, 180, 1, TRUE);

INSERT INTO resource_deposit (map_region_id, item_id, center_x, center_y, estimated_yield, richness) VALUES
                                                                                                         (1, 1,   30,  -20, 3500000.00, 'NORMAL'),    -- Iron near Main Bus
                                                                                                         (1, 2,  -40,   15, 2200000.00, 'NORMAL'),    -- Copper near Main Bus
                                                                                                         (1, 4,   50,   60,  800000.00, 'LOW'),        -- Stone
                                                                                                         (1, 3,  -60,  -50, 1500000.00, 'NORMAL'),    -- Coal
                                                                                                         (2, 1,  160,  -70, 8500000.00, 'VERY_HIGH'),  -- Rich iron at Outpost 7
                                                                                                         (2, 2,  140,  -90, 1200000.00, 'LOW'),        -- Small copper at Outpost 7
                                                                                                         (3, 1, -180,   50, 1800000.00, 'NORMAL'),     -- Iron near Spaghetti
                                                                                                         (3, 2, -220,   30, 2000000.00, 'NORMAL'),     -- Copper near Spaghetti
                                                                                                         (6, 2, -120, -210,12000000.00, 'VERY_HIGH');  -- Massive copper, unexplored

INSERT INTO biter_nest (map_region_id, nest_type, center_x, center_y, estimated_pop, destroyed) VALUES
                                                                                                    (1, 'SMALL',    100,  100,  15, TRUE),
                                                                                                    (1, 'SMALL',   -100,  -80,  20, TRUE),
                                                                                                    (2, 'MEDIUM',   200, -120,  45, FALSE),   -- Active near Outpost 7
                                                                                                    (2, 'SMALL',    180,  -50,  12, FALSE),
                                                                                                    (3, 'BIG',     -300,   80, 120, FALSE),   -- Big nest near Spaghetti
                                                                                                    (3, 'MEDIUM',  -250,   20,  60, FALSE),
                                                                                                    (4, 'BEHEMOTH',  50,  500, 300, FALSE),   -- Far north, not yet a problem
                                                                                                    (4, 'BIG',      -80,  450, 150, FALSE);

INSERT INTO pollution_zone (factory_id, map_region_id, radius_chunks, intensity, last_measured) VALUES
                                                                                                    (1, 1, 12, 847.50,  '2024-08-15 12:00:00'),
                                                                                                    (2, 2,  4, 120.00,  '2024-08-15 12:00:00'),
                                                                                                    (3, 3,  9, 1250.75, '2024-08-15 12:00:00');


-- ============================================================================
-- POWER GRID
-- ============================================================================

INSERT INTO power_source (factory_id, source_type, output_kw, count, efficiency) VALUES
                                                                                     (1, 'steam-engine',  900, 12, 1.00),
                                                                                     (1, 'solar-panel',    60, 50, 0.70),
                                                                                     (1, 'accumulator',     0, 20, 1.00),
                                                                                     (2, 'steam-engine',  900,  3, 1.00),
                                                                                     (3, 'nuclear-reactor', 40000, 1, 0.85);
-- 40 MW nuclear for 15 machines. Peak Spaghetti overengineering.

INSERT INTO power_pole (id, factory_id, pole_type, pos_x, pos_y, coverage_radius) VALUES
                                                                                      (1, 1, 'substation',           0,   0, 18),
                                                                                      (2, 1, 'substation',          30,   0, 18),
                                                                                      (3, 1, 'substation',          60,   0, 18),
                                                                                      (4, 1, 'medium-electric-pole', 15, 20,  9),
                                                                                      (5, 1, 'medium-electric-pole', 45, 20,  9),
                                                                                      (6, 2, 'small-electric-pole', 150, -80,  5),
                                                                                      (7, 2, 'small-electric-pole', 158, -80,  5),
                                                                                      (8, 3, 'substation',        -200,  45, 18),
                                                                                      (9, 3, 'big-electric-pole', -180,  45, 30);

INSERT INTO power_connection (from_pole_id, to_pole_id, wire_type) VALUES
                                                                       (1, 2, 'copper'), (2, 3, 'copper'), (1, 4, 'copper'),
                                                                       (2, 5, 'copper'), (6, 7, 'copper'), (8, 9, 'copper');

INSERT INTO power_consumption_log (factory_id, measured_at, consumption_kw, production_kw, satisfaction) VALUES
                                                                                                             (1, '2024-08-15 10:00:00', 12400, 12900, 100.00),
                                                                                                             (1, '2024-08-15 11:00:00', 12600, 12900,  99.80),
                                                                                                             (1, '2024-08-15 12:00:00', 13100, 12900,  98.47),  -- Brownout!
                                                                                                             (1, '2024-08-15 13:00:00', 12800, 12900, 100.00),
                                                                                                             (2, '2024-08-15 10:00:00',  2100,  2700, 100.00),
                                                                                                             (2, '2024-08-15 11:00:00',  2100,  2700, 100.00),
                                                                                                             (2, '2024-08-15 12:00:00',  2100,  2700, 100.00),
                                                                                                             (3, '2024-08-15 10:00:00',  4200, 34000, 100.00),  -- 12% utilization
                                                                                                             (3, '2024-08-15 11:00:00',  4100, 34000, 100.00),
                                                                                                             (3, '2024-08-15 12:00:00',  4300, 34000, 100.00);


-- ============================================================================
-- LOGISTICS & TRANSPORT
-- ============================================================================

INSERT INTO transport_network (id, factory_id, name, belt_tier, total_length_tiles) VALUES
                                                                                        (1, 1, 'Main Iron Bus',      1, 340),
                                                                                        (2, 1, 'Main Copper Bus',    1, 280),
                                                                                        (3, 1, 'Green Circuit Feed', 1, 120),
                                                                                        (4, 1, 'Science Output',     2, 200),
                                                                                        (5, 3, 'The Spaghetti',      1, 890);   -- 890 tiles of tangled belt

INSERT INTO transport_route (transport_network_id, item_id, from_label, to_label, throughput_per_sec, saturated) VALUES
                                                                                                                     (1,  5, 'Iron Smelters',      'Main Bus Junction',   12.50, FALSE),
                                                                                                                     (1,  5, 'Main Bus Junction',  'Gear Assemblers',      4.00, FALSE),
                                                                                                                     (1,  5, 'Main Bus Junction',  'Circuit Assemblers',   2.00, FALSE),
                                                                                                                     (2,  6, 'Copper Smelters',    'Main Bus Junction',    8.00, FALSE),
                                                                                                                     (2,  6, 'Main Bus Junction',  'Wire Assemblers',      6.00, TRUE),  -- Saturated!
                                                                                                                     (3, 10, 'Circuit Assemblers', 'Science Assemblers',   4.00, FALSE),
                                                                                                                     (4, 14, 'Science Assemblers', 'Labs',                  1.20, FALSE),
                                                                                                                     (5,  5, 'Somewhere',          'Somewhere Else',        3.00, FALSE);

INSERT INTO train_station (id, factory_id, name, pos_x, pos_y, is_loading, enabled) VALUES
                                                                                        (1, 1, '[Main Bus] Iron Unload',    -30,   0, FALSE, TRUE),
                                                                                        (2, 1, '[Main Bus] Copper Unload',  -30,  10, FALSE, TRUE),
                                                                                        (3, 2, '[Outpost 7] Iron Load',     155, -80, TRUE,  TRUE),
                                                                                        (4, 2, '[Outpost 7] Copper Load',   145, -80, TRUE,  TRUE),
                                                                                        (5, 3, '[Spaghetti] General Depot', -200, 50, FALSE, TRUE);

INSERT INTO train_schedule (id, train_name, origin_station_id, dest_station_id, locomotive_count, wagon_count, round_trip_seconds, active) VALUES
                                                                                                                                               (1, 'Iron Express',      3, 1, 2, 4, 180, TRUE),
                                                                                                                                               (2, 'Copper Runner',     4, 2, 1, 2, 200, TRUE),
                                                                                                                                               (3, 'Spaghetti Supply',  1, 5, 1, 1, 300, FALSE);
-- Spaghetti Supply disabled. Nobody wants to go there.

INSERT INTO train_cargo_manifest (train_schedule_id, item_id, target_quantity, actual_quantity) VALUES
                                                                                                    (1, 1, 8000, 7850),
                                                                                                    (2, 2, 4000, 4000),
                                                                                                    (3, 5, 2000,    0);   -- Empty (train disabled)

INSERT INTO logistic_robot_port (factory_id, pos_x, pos_y, robot_count, charge_slots, coverage_radius) VALUES
                                                                                                           (1,    0,  30, 50, 4, 25),
                                                                                                           (1,   40,  30, 30, 4, 25),
                                                                                                           (3, -200,  60, 10, 4, 25);


-- ============================================================================
-- TECHNOLOGY TREE
-- ============================================================================

INSERT INTO technology (id, name, description, tier, research_time, researched, researched_at) VALUES
                                                                                                   ( 1, 'Automation',           'Unlocks Assembling Machine 1',              1,   10.00, TRUE,  '2024-01-16 10:00:00'),
                                                                                                   ( 2, 'Logistics',            'Unlocks Transport Belt and Inserter',       1,   15.00, TRUE,  '2024-01-16 12:00:00'),
                                                                                                   ( 3, 'Electronics',          'Unlocks Electronic Circuit',                1,   15.00, TRUE,  '2024-01-17 08:00:00'),
                                                                                                   ( 4, 'Turrets',              'Unlocks Gun Turret',                        1,   10.00, TRUE,  '2024-01-17 14:00:00'),
                                                                                                   ( 5, 'Stone Wall',           'Unlocks Stone Wall for defense',            1,    5.00, TRUE,  '2024-01-17 15:00:00'),
                                                                                                   ( 6, 'Automation 2',         'Unlocks Assembling Machine 2',              2,   40.00, TRUE,  '2024-02-01 09:00:00'),
                                                                                                   ( 7, 'Logistics 2',          'Unlocks Fast Transport Belt and Inserter',  2,   60.00, TRUE,  '2024-03-15 16:00:00'),
                                                                                                   ( 8, 'Advanced Electronics', 'Unlocks Advanced Circuit',                  2,   80.00, FALSE, NULL),
                                                                                                   ( 9, 'Nuclear Power',        'Unlocks Nuclear Reactor and Fuel',          3,  200.00, FALSE, NULL),
                                                                                                   (10, 'Laser Turrets',        'Unlocks Laser Turret defense',              2,  100.00, FALSE, NULL),
                                                                                                   (11, 'Solar Energy',         'Unlocks Solar Panel and Accumulator',       2,   50.00, TRUE,  '2024-02-20 11:00:00'),
                                                                                                   (12, 'Robotics',             'Unlocks Logistic Robots and Roboport',      2,   80.00, TRUE,  '2024-04-10 14:00:00'),
                                                                                                   (13, 'Railway',              'Unlocks Trains and Rails',                   2,   40.00, TRUE,  '2024-02-10 10:00:00'),
                                                                                                   (14, 'Flamethrower',         'Unlocks Flamethrower Turret',               2,   60.00, FALSE, NULL),
                                                                                                   (15, 'Rocketry',             'Unlocks Rocket Silo — the endgame',         4, 1000.00, FALSE, NULL);

INSERT INTO technology_prerequisite (technology_id, prerequisite_id) VALUES
                                                                         ( 6,  1),  -- Automation 2 ← Automation
                                                                         ( 7,  2),  -- Logistics 2 ← Logistics
                                                                         ( 8,  3),  -- Advanced Electronics ← Electronics
                                                                         (10,  4),  -- Laser Turrets ← Turrets
                                                                         (10,  8),  -- Laser Turrets ← Advanced Electronics
                                                                         ( 9,  8),  -- Nuclear Power ← Advanced Electronics
                                                                         (11,  3),  -- Solar Energy ← Electronics
                                                                         (12,  3),  -- Robotics ← Electronics
                                                                         (12,  7),  -- Robotics ← Logistics 2
                                                                         (13,  1),  -- Railway ← Automation
                                                                         (14,  4),  -- Flamethrower ← Turrets
                                                                         (15,  8),  -- Rocketry ← Advanced Electronics
                                                                         (15,  9),  -- Rocketry ← Nuclear Power
                                                                         (15, 12);  -- Rocketry ← Robotics

INSERT INTO technology_unlock (technology_id, recipe_id) VALUES
                                                             (1,  4),  -- Automation → Iron Gear Wheel
                                                             (2,  8),  -- Logistics → Transport Belt
                                                             (2,  9),  -- Logistics → Inserter
                                                             (3,  6),  -- Electronics → Electronic Circuit
                                                             (4,  7);  -- Turrets → Firearm Magazine

INSERT INTO science_pack_requirement (technology_id, item_id, quantity) VALUES
                                                                            ( 1, 14,  10),                          -- Tier 1: red only
                                                                            ( 2, 14,  20),
                                                                            ( 3, 14,  20),
                                                                            ( 4, 14,  10),
                                                                            ( 5, 14,   5),
                                                                            ( 6, 14,  40), ( 6, 15,  40),          -- Tier 2: red + green
                                                                            ( 7, 14,  60), ( 7, 15,  60),
                                                                            ( 8, 14,  80), ( 8, 15,  80),
                                                                            ( 9, 14, 200), ( 9, 15, 200),
                                                                            (10, 14, 100), (10, 15, 100),
                                                                            (11, 14,  50), (11, 15,  50),
                                                                            (12, 14,  80), (12, 15,  80),
                                                                            (13, 14,  40), (13, 15,  40),
                                                                            (14, 14,  60), (14, 15,  60),
                                                                            (15, 14, 1000), (15, 15, 1000);        -- Rocketry: enormous


-- ============================================================================
-- COMBAT & DEFENSE
-- ============================================================================

INSERT INTO defensive_wall (factory_id, wall_type, segments, perimeter_side) VALUES
                                                                                 (1, 'stone-wall', 120, 'NORTH'),
                                                                                 (1, 'stone-wall', 120, 'SOUTH'),
                                                                                 (1, 'stone-wall',  80, 'EAST'),
                                                                                 (1, 'stone-wall',  80, 'WEST'),
                                                                                 (2, 'stone-wall',  40, 'NORTH'),
                                                                                 (2, 'stone-wall',  40, 'EAST');
-- Spaghetti Factory: no walls. Living dangerously.

INSERT INTO turret (id, factory_id, turret_type, pos_x, pos_y, kills, operational) VALUES
                                                                                       ( 1, 1, 'gun-turret',   60,   50, 234, TRUE),
                                                                                       ( 2, 1, 'gun-turret',   60,  -50, 189, TRUE),
                                                                                       ( 3, 1, 'gun-turret',  -60,   50, 156, TRUE),
                                                                                       ( 4, 1, 'gun-turret',  -60,  -50, 201, TRUE),
                                                                                       ( 5, 1, 'gun-turret',    0,   60,  87, TRUE),
                                                                                       ( 6, 1, 'gun-turret',    0,  -60, 112, TRUE),
                                                                                       ( 7, 2, 'gun-turret',  170,  -80,  45, TRUE),
                                                                                       ( 8, 2, 'gun-turret',  150,  -60,  32, TRUE),
                                                                                       ( 9, 3, 'gun-turret', -180,   45,   3, FALSE),   -- Broken
                                                                                       (10, 3, 'gun-turret', -200,   60,  18, TRUE);

INSERT INTO turret_ammunition (turret_id, item_id, loaded, capacity) VALUES
                                                                         ( 1, 11, 180, 200),
                                                                         ( 2, 11, 165, 200),
                                                                         ( 3, 11, 200, 200),
                                                                         ( 4, 11, 190, 200),
                                                                         ( 5, 11,  45, 200),   -- Running low
                                                                         ( 6, 11, 130, 200),
                                                                         ( 7, 11, 200, 200),
                                                                         ( 8, 11, 200, 200),
                                                                         ( 9, 11,   0, 200),   -- Empty AND broken. Peak Spaghetti.
                                                                         (10, 11,  90, 200);

-- Attack log: escalating biter attacks (Main Bus = high pollution → more attacks)
INSERT INTO attack_log (factory_id, attacked_at, biter_count, spitter_count, damage_dealt, walls_broken, repelled, duration_sec) VALUES
                                                                                                                                     (1, '2024-07-18 03:22:00',  8,  2,  150.00,  0, TRUE,  45),
                                                                                                                                     (1, '2024-07-21 22:15:00', 12,  4,  340.00,  2, TRUE,  80),
                                                                                                                                     (1, '2024-07-25 01:45:00', 15,  5,  520.00,  3, TRUE, 120),
                                                                                                                                     (1, '2024-07-28 04:10:00', 10,  3,  280.00,  1, TRUE,  60),
                                                                                                                                     (1, '2024-08-01 23:50:00', 20,  8,  890.00,  5, TRUE, 180),
                                                                                                                                     (1, '2024-08-03 02:30:00', 18,  6,  670.00,  4, TRUE, 150),
                                                                                                                                     (1, '2024-08-05 04:00:00', 25, 10, 1200.00,  8, TRUE, 240),
                                                                                                                                     (1, '2024-08-08 01:15:00', 14,  5,  450.00,  2, TRUE,  90),
                                                                                                                                     (1, '2024-08-10 03:40:00', 22,  9, 1050.00,  6, TRUE, 200),
                                                                                                                                     (1, '2024-08-12 02:20:00', 30, 12, 1600.00, 10, TRUE, 300),
                                                                                                                                     (1, '2024-08-14 00:45:00', 16,  6,  580.00,  3, TRUE, 110),
                                                                                                                                     (1, '2024-08-15 04:30:00', 35, 15, 2100.00, 12, TRUE, 360),
                                                                                                                                     -- Outpost 7 (lighter attacks)
                                                                                                                                     (2, '2024-07-22 05:00:00',  5,  1,   80.00,  0, TRUE,  30),
                                                                                                                                     (2, '2024-08-01 04:30:00',  8,  2,  150.00,  0, TRUE,  45),
                                                                                                                                     (2, '2024-08-10 03:00:00',  6,  2,  120.00,  1, TRUE,  40),
                                                                                                                                     -- Spaghetti Factory (frequent, poorly defended, some NOT repelled)
                                                                                                                                     (3, '2024-07-16 02:00:00', 12,  4,  400.00,  0, TRUE,   90),
                                                                                                                                     (3, '2024-07-19 01:30:00', 15,  6,  650.00,  0, TRUE,  120),
                                                                                                                                     (3, '2024-07-22 03:45:00', 20,  8, 1100.00,  0, FALSE, 300),
                                                                                                                                     (3, '2024-07-25 04:15:00', 10,  3,  300.00,  0, TRUE,   70),
                                                                                                                                     (3, '2024-07-30 02:00:00', 25, 10, 1400.00,  0, FALSE, 350),
                                                                                                                                     (3, '2024-08-02 01:00:00', 14,  5,  520.00,  0, TRUE,  100),
                                                                                                                                     (3, '2024-08-06 03:30:00', 18,  7,  780.00,  0, TRUE,  140),
                                                                                                                                     (3, '2024-08-09 02:45:00', 30, 12, 1800.00,  0, FALSE, 400),
                                                                                                                                     (3, '2024-08-12 01:15:00', 12,  4,  380.00,  0, TRUE,   85),
                                                                                                                                     (3, '2024-08-15 04:00:00', 22,  9, 1100.00,  0, TRUE,  200);


-- ============================================================================
-- BLUEPRINTS
-- ============================================================================

INSERT INTO blueprint_book (id, name, description, created_by, created_at) VALUES
                                                                               (1, 'Standard Builds',  'Battle-tested designs for common setups', 3, '2024-01-20 10:00:00'),
                                                                               (2, 'Charlie''s Ideas', 'Experimental. Use at your own risk.',     4, '2024-06-15 14:00:00');

INSERT INTO blueprint (id, name, description, blueprint_book_id, created_by, width_tiles, height_tiles, created_at, last_used_at) VALUES
                                                                                                                                      (1, 'Balanced Smelter Array',  '48 furnaces, 24 iron + 24 copper, belt balancers',    1, 3, 30, 60, '2024-01-20 10:00:00', '2024-07-01 09:00:00'),
                                                                                                                                      (2, 'Red Science Setup',       '4x assemblers for automation science packs',           1, 3, 20, 15, '2024-01-25 11:00:00', '2024-06-15 14:00:00'),
                                                                                                                                      (3, 'Green Circuit Block',     '8x assemblers for green circuits + copper wire feed',  1, 1, 25, 20, '2024-02-10 09:00:00', '2024-08-01 08:00:00'),
                                                                                                                                      (4, 'Turret Defense Line',     'Gun turrets with ammo belt feed, 6-turret segment',    1, 3, 40,  5, '2024-03-01 16:00:00', '2024-07-20 12:00:00'),
                                                                                                                                      (5, 'The Mega Spaghetti',      'Don''t ask. It makes green science. Sometimes.',       2, 4, 80, 80, '2024-06-20 23:00:00', NULL);

INSERT INTO blueprint_entity (blueprint_id, entity_type, item_id, relative_x, relative_y, direction) VALUES
                                                                                                         (1, 'furnace',            NULL,  0,  0, 0),
                                                                                                         (1, 'furnace',            NULL,  0,  3, 0),
                                                                                                         (1, 'furnace',            NULL,  0,  6, 0),
                                                                                                         (1, 'transport-belt',     NULL,  1,  0, 4),
                                                                                                         (1, 'transport-belt',     NULL,  1,  3, 4),
                                                                                                         (1, 'inserter',           NULL,  2,  0, 2),
                                                                                                         (1, 'inserter',           NULL,  2,  3, 2),
                                                                                                         (3, 'assembling-machine', NULL,  0,  0, 0),
                                                                                                         (3, 'assembling-machine', NULL,  0,  4, 0),
                                                                                                         (3, 'assembling-machine', NULL,  0,  8, 0),
                                                                                                         (3, 'inserter',           NULL,  3,  0, 2),
                                                                                                         (3, 'transport-belt',     NULL,  4,  0, 4);

INSERT INTO blueprint_tag (blueprint_id, tag) VALUES
                                                  (1, 'smelting'), (1, 'starter'), (1, 'balanced'),
                                                  (2, 'science'),  (2, 'red'),     (2, 'starter'),
                                                  (3, 'circuits'), (3, 'green'),   (3, 'intermediate'),
                                                  (4, 'defense'),  (4, 'turrets'), (4, 'perimeter'),
                                                  (5, 'spaghetti'), (5, 'cursed'), (5, 'do-not-use');


-- ============================================================================
-- ALERTS & MONITORING
-- ============================================================================

INSERT INTO alert_rule (id, factory_id, metric, operator, threshold, enabled) VALUES
                                                                                  (1, 1, 'POWER_SATISFACTION', 'LT',   95.00, TRUE),
                                                                                  (2, 1, 'IDLE_MACHINES',      'GT',    0.00, TRUE),
                                                                                  (3, 1, 'POLLUTION_LEVEL',    'GT', 1000.00, TRUE),
                                                                                  (4, 1, 'AMMO_LOW',           'LT',   50.00, TRUE),
                                                                                  (5, 2, 'POWER_SATISFACTION', 'LT',   95.00, TRUE),
                                                                                  (6, 3, 'IDLE_MACHINES',      'GT',    0.00, FALSE);
-- Spaghetti idle machine alert: DISABLED. It fired constantly.

INSERT INTO factory_alert (id, factory_id, alert_rule_id, machine_id, severity, title, detail, triggered_at, resolved_at) VALUES
                                                                                                                              (1, 1, 2, NULL, 'WARNING',
                                                                                                                               '2 idle assembling machines detected',
                                                                                                                               'Machines in Main Bus Alpha have no recipe assigned. They consume 150kW combined while producing nothing.',
                                                                                                                               '2024-08-14 08:00:00', NULL),
                                                                                                                              (2, 1, 4, NULL, 'WARNING',
                                                                                                                               'Turret ammunition running low',
                                                                                                                               'Turret #5 (north perimeter) has 45/200 rounds remaining.',
                                                                                                                               '2024-08-14 12:00:00', NULL),
                                                                                                                              (3, 1, 1, NULL, 'INFO',
                                                                                                                               'Brief power brownout detected',
                                                                                                                               'Power satisfaction dropped to 98.47% at 12:00. Consider adding steam engines.',
                                                                                                                               '2024-08-15 12:05:00', '2024-08-15 12:30:00'),
                                                                                                                              (4, 3, NULL, NULL, 'CRITICAL',
                                                                                                                               'Spaghetti Factory breached',
                                                                                                                               'Biter attack at 02:45 on Aug 9 was not repelled. 30 biters + 12 spitters broke through.',
                                                                                                                               '2024-08-09 03:30:00', '2024-08-10 14:00:00');

INSERT INTO alert_acknowledgment (factory_alert_id, player_id, acknowledged_at, note) VALUES
                                                                                          (3, 1, '2024-08-15 12:35:00', 'Added 2 more steam engines. Should be fine now.'),
                                                                                          (4, 4, '2024-08-10 14:00:00', 'Fixed the turret. Added ammo. Might need walls.');


-- ============================================================================
-- MODULES
-- ============================================================================

INSERT INTO module_type (id, name, category, tier, speed_bonus, productivity_bonus, energy_penalty, pollution_penalty) VALUES
                                                                                                                           (1, 'Speed Module 1',        'SPEED',        1,  0.20, 0.00, 0.50, 0.00),
                                                                                                                           (2, 'Speed Module 2',        'SPEED',        2,  0.30, 0.00, 0.60, 0.00),
                                                                                                                           (3, 'Speed Module 3',        'SPEED',        3,  0.50, 0.00, 0.70, 0.00),
                                                                                                                           (4, 'Productivity Module 1', 'PRODUCTIVITY', 1,  0.00, 0.04, 0.40, 0.05),
                                                                                                                           (5, 'Productivity Module 2', 'PRODUCTIVITY', 2,  0.00, 0.06, 0.60, 0.07),
                                                                                                                           (6, 'Productivity Module 3', 'PRODUCTIVITY', 3,  0.00, 0.10, 0.80, 0.10),
                                                                                                                           (7, 'Efficiency Module 1',   'EFFICIENCY',   1,  0.00, 0.00,-0.30, 0.00),
                                                                                                                           (8, 'Efficiency Module 2',   'EFFICIENCY',   2,  0.00, 0.00,-0.40, 0.00),
                                                                                                                           (9, 'Efficiency Module 3',   'EFFICIENCY',   3,  0.00, 0.00,-0.50, 0.00);

-- Speed modules in the tier-2 red science assemblers (machine IDs 29-32)
INSERT INTO machine_module (machine_id, module_type_id, slot_index) VALUES
                                                                        (29, 1, 0), (29, 1, 1),
                                                                        (30, 1, 0),
                                                                        (31, 1, 0),
                                                                        (32, 1, 0);


-- ============================================================================
-- ACTIVITY LOG
-- ============================================================================

INSERT INTO activity_log (player_id, factory_id, action, detail, occurred_at) VALUES
                                                                                  (3, 1, 'FACTORY_CREATED',    'Established Main Bus Alpha at spawn point',                '2024-01-15 08:00:00'),
                                                                                  (3, 2, 'FACTORY_CREATED',    'Established Iron Outpost #7 near eastern iron fields',     '2024-01-20 14:00:00'),
                                                                                  (1, 1, 'MACHINE_PLACED',     'Added 12 assembling machines for copper wire production',  '2024-02-01 10:00:00'),
                                                                                  (1, 1, 'MACHINE_PLACED',     'Added 8 assembling machines for green circuit production', '2024-02-05 09:00:00'),
                                                                                  (3, 1, 'RECIPE_CONFIGURED',  'Assigned copper wire recipe to new assemblers',            '2024-02-01 10:30:00'),
                                                                                  (3, 1, 'TRAIN_SCHEDULED',    'Set up Iron Express route from Outpost #7',                '2024-02-15 11:00:00'),
                                                                                  (1, 1, 'MACHINE_UPGRADED',   'Upgraded 4 red science assemblers to tier 2',              '2024-03-01 09:00:00'),
                                                                                  (4, 3, 'FACTORY_CREATED',    'Built The Spaghetti Factory during night shift',           '2024-06-01 23:00:00'),
                                                                                  (4, 3, 'MACHINE_PLACED',     'Placed 15 machines. Layout: improvised.',                  '2024-06-02 02:00:00'),
                                                                                  (4, 3, 'POWER_SOURCE_ADDED', 'Installed nuclear reactor. Seemed like a good idea.',      '2024-06-03 01:00:00'),
                                                                                  (2, 1, 'ALERT_REVIEWED',     'Reviewed idle machine alert. Will address next sprint.',   '2024-08-14 09:00:00'),
                                                                                  (1, 2, 'MACHINE_PLACED',     'Added 2 assemblers for green circuits to outpost',         '2024-08-01 15:00:00'),
                                                                                  -- ↑ Steve adding the orphaned green circuit machines without copper wire supply.
                                                                                  -- This is the logical error the AI will find.
                                                                                  (4, 3, 'TURRET_REPAIRED',    'Fixed turret #9 after biter breach. Need more walls.',     '2024-08-10 14:00:00');


-- ============================================================================
-- SEQUENCE RESETS
-- ============================================================================

SELECT setval('item_id_seq',                    (SELECT COALESCE(MAX(id), 1) FROM item));
SELECT setval('recipe_id_seq',                  (SELECT COALESCE(MAX(id), 1) FROM recipe));
SELECT setval('factory_id_seq',                 (SELECT COALESCE(MAX(id), 1) FROM factory));
SELECT setval('machine_id_seq',                 (SELECT COALESCE(MAX(id), 1) FROM machine));
SELECT setval('player_id_seq',                  (SELECT COALESCE(MAX(id), 1) FROM player));
SELECT setval('factory_assignment_id_seq',      (SELECT COALESCE(MAX(id), 1) FROM factory_assignment));
SELECT setval('player_inventory_id_seq',        (SELECT COALESCE(MAX(id), 1) FROM player_inventory));
SELECT setval('activity_log_id_seq',            (SELECT COALESCE(MAX(id), 1) FROM activity_log));
SELECT setval('terrain_type_id_seq',            (SELECT COALESCE(MAX(id), 1) FROM terrain_type));
SELECT setval('map_region_id_seq',              (SELECT COALESCE(MAX(id), 1) FROM map_region));
SELECT setval('resource_deposit_id_seq',        (SELECT COALESCE(MAX(id), 1) FROM resource_deposit));
SELECT setval('biter_nest_id_seq',              (SELECT COALESCE(MAX(id), 1) FROM biter_nest));
SELECT setval('pollution_zone_id_seq',          (SELECT COALESCE(MAX(id), 1) FROM pollution_zone));
SELECT setval('power_source_id_seq',            (SELECT COALESCE(MAX(id), 1) FROM power_source));
SELECT setval('power_pole_id_seq',              (SELECT COALESCE(MAX(id), 1) FROM power_pole));
SELECT setval('power_connection_id_seq',        (SELECT COALESCE(MAX(id), 1) FROM power_connection));
SELECT setval('power_consumption_log_id_seq',   (SELECT COALESCE(MAX(id), 1) FROM power_consumption_log));
SELECT setval('transport_network_id_seq',       (SELECT COALESCE(MAX(id), 1) FROM transport_network));
SELECT setval('transport_route_id_seq',         (SELECT COALESCE(MAX(id), 1) FROM transport_route));
SELECT setval('train_station_id_seq',           (SELECT COALESCE(MAX(id), 1) FROM train_station));
SELECT setval('train_schedule_id_seq',          (SELECT COALESCE(MAX(id), 1) FROM train_schedule));
SELECT setval('train_cargo_manifest_id_seq',    (SELECT COALESCE(MAX(id), 1) FROM train_cargo_manifest));
SELECT setval('logistic_robot_port_id_seq',     (SELECT COALESCE(MAX(id), 1) FROM logistic_robot_port));
SELECT setval('technology_id_seq',              (SELECT COALESCE(MAX(id), 1) FROM technology));
SELECT setval('technology_unlock_id_seq',       (SELECT COALESCE(MAX(id), 1) FROM technology_unlock));
SELECT setval('science_pack_requirement_id_seq',(SELECT COALESCE(MAX(id), 1) FROM science_pack_requirement));
SELECT setval('defensive_wall_id_seq',          (SELECT COALESCE(MAX(id), 1) FROM defensive_wall));
SELECT setval('turret_id_seq',                  (SELECT COALESCE(MAX(id), 1) FROM turret));
SELECT setval('turret_ammunition_id_seq',       (SELECT COALESCE(MAX(id), 1) FROM turret_ammunition));
SELECT setval('attack_log_id_seq',              (SELECT COALESCE(MAX(id), 1) FROM attack_log));
SELECT setval('blueprint_book_id_seq',          (SELECT COALESCE(MAX(id), 1) FROM blueprint_book));
SELECT setval('blueprint_id_seq',              (SELECT COALESCE(MAX(id), 1) FROM blueprint));
SELECT setval('blueprint_entity_id_seq',        (SELECT COALESCE(MAX(id), 1) FROM blueprint_entity));
SELECT setval('blueprint_tag_id_seq',           (SELECT COALESCE(MAX(id), 1) FROM blueprint_tag));
SELECT setval('alert_rule_id_seq',              (SELECT COALESCE(MAX(id), 1) FROM alert_rule));
SELECT setval('factory_alert_id_seq',           (SELECT COALESCE(MAX(id), 1) FROM factory_alert));
SELECT setval('alert_acknowledgment_id_seq',    (SELECT COALESCE(MAX(id), 1) FROM alert_acknowledgment));
SELECT setval('module_type_id_seq',             (SELECT COALESCE(MAX(id), 1) FROM module_type));
SELECT setval('machine_module_id_seq',          (SELECT COALESCE(MAX(id), 1) FROM machine_module));