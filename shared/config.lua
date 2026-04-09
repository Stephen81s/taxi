-- ============================================================
--  Downtown Cab Co. - Configuration v3.3
-- ============================================================

Config = {}

Config.MenuKey         = 'F6'
Config.TarifKm         = 150.0
Config.TipMin          = 5
Config.TipMax          = 20
Config.CompanyShare    = 0.50
Config.DriverShare     = 0.50
Config.CallIntervalMin = 8
Config.CallIntervalMax = 20
Config.PickupRadius    = 10.0
Config.DropRadius      = 25.0
Config.TaxiVehicles    = { 'taxi', 'cabbie', 'taxiargentina' }
Config.CompanyName     = 'Downtown Cab Co.'
Config.CompanyAccount  = 'society_downtowncab'

-- ──────────────────────────────────────────────────────────
--  ZONES INTERDITES
-- ──────────────────────────────────────────────────────────
Config.ForbiddenZones = {
    { label = 'Fort Zancudo',       x = -2047.0, y = 3132.0,  radius = 800.0 },
    { label = 'Prison Bolingbroke', x =  1650.0, y = 2570.0,  radius = 350.0 },
    { label = 'Ballas Territory',   x =   130.0, y =-1750.0,  radius = 300.0 },
    { label = 'Families Territory', x =    85.0, y =-1960.0,  radius = 250.0 },
    { label = 'Vagos Territory',    x =   360.0, y =-2060.0,  radius = 300.0 },
    { label = 'Port Terminal',      x =   840.0, y =-2990.0,  radius = 600.0 },
    { label = 'Altruist Camp',      x = -1140.0, y = 4900.0,  radius = 300.0 },
}

-- ──────────────────────────────────────────────────────────
--  SPAWN POINTS — coordonnées testées SUR LE TROTTOIR
--  z = hauteur exacte du trottoir
--  h = heading du PNJ (dos au bâtiment, face à la rue)
-- ──────────────────────────────────────────────────────────
Config.SpawnPoints = {
    -- Centre-ville
    { label = 'Maze Bank Avenue',       x =  223.5, y = -810.4, z =  30.73, h = 250.0 },
    { label = 'Elgin Avenue',           x =  375.8, y = -692.6, z =  29.29, h = 160.0 },
    { label = 'Power Street',           x =  459.2, y = -803.8, z =  29.49, h = 90.0  },
    { label = 'Alta Street',            x = -273.6, y = -959.4, z =  31.22, h = 90.0  },
    { label = 'Pillbox Hill N',         x =  236.4, y = -703.8, z =  33.99, h = 90.0  },
    { label = 'Clinton Avenue',         x =  152.4, y = -669.2, z =  33.5,  h = 180.0 },
    { label = 'Olympic Freeway',        x =  178.6, y = -1002.4,z =  29.34, h = 270.0 },
    { label = "Adam's Apple Blvd",      x =  270.8, y = -856.6, z =  29.69, h = 180.0 },
    { label = 'Atlee Street',           x =  398.2, y = -997.8, z =  29.69, h = 90.0  },
    { label = 'Occupation Ave',         x =  136.4, y = -1092.2,z =  29.38, h = 90.0  },
    -- Little Seoul / Vespucci
    { label = 'Little Seoul',           x = -724.8, y = -905.4, z =  19.16, h = 90.0  },
    { label = 'Innocence Blvd',         x = -571.4, y = -931.8, z =  23.86, h = 270.0 },
    { label = 'Vespucci Blvd',          x = -797.4, y =-1075.6, z =   9.18, h = 0.0   },
    { label = 'Great Ocean Hwy',        x =-1244.8, y =-1471.4, z =   4.18, h = 90.0  },
    { label = 'Del Perro Beach',        x =-1675.6, y = -963.4, z =  13.00, h = 90.0  },
    { label = 'Morningwood Blvd',       x = -327.4, y = -152.6, z =  39.01, h = 90.0  },
    { label = 'West Eclipse Blvd',      x =-1040.6, y = -256.8, z =  37.76, h = 0.0   },
    { label = 'Vespucci Canals',        x =-1186.4, y = -784.2, z =  17.32, h = 180.0 },
    -- Rockford Hills / Vinewood
    { label = 'Rockford Drive',         x = -891.6, y =  181.4, z =  73.50, h = 180.0 },
    { label = 'Vinewood Blvd',          x =  -95.4, y =  244.6, z =  97.90, h = 270.0 },
    { label = 'Hawick Avenue',          x = -351.8, y =   52.4, z =  47.80, h = 90.0  },
    { label = 'Dorset Drive',           x = -697.4, y =  274.2, z =  83.80, h = 270.0 },
    -- Strawberry / South LS
    { label = 'Grove Street',           x =   84.6, y =-1961.4, z =  21.03, h = 90.0  },
    { label = 'Forum Drive',            x =  126.8, y =-1754.8, z =  29.48, h = 270.0 },
    { label = 'Davis Ave',              x =  109.4, y =-1714.6, z =  29.41, h = 90.0  },
    -- East LS
    { label = 'Mirror Park',            x = 1171.4, y = -516.8, z =  66.95, h = 180.0 },
    { label = 'Dutch London Street',    x =  979.8, y = -727.4, z =  57.84, h = 270.0 },
    { label = 'Carson Ave',             x =  651.8, y =-1004.6, z =  22.43, h = 90.0  },
    -- Sandy Shores / Countryside
    { label = 'Sandy Shores Main St',   x = 1851.4, y = 3682.6, z =  33.32, h = 270.0 },
    { label = 'Paleto Bay',             x = -270.4, y = 6231.8, z =  31.48, h = 90.0  },
    { label = 'Harmony Blvd',           x =  544.8, y = 2667.4, z =  42.06, h = 270.0 },
    { label = 'Grapeseed Ave',          x = 1696.4, y = 4838.6, z =  42.06, h = 270.0 },
}

-- ──────────────────────────────────────────────────────────
--  DROP POINTS — différents des spawn points
-- ──────────────────────────────────────────────────────────
Config.DropPoints = {
    -- ── CENTRE-VILLE (zone dense, facile d'accès) ─────────
    { label = 'Pillbox Hospital',       x =  298.4, y = -584.8, z =  43.26, h = 0.0   },
    { label = 'Maze Bank Tower',        x =  -78.4, y = -820.8, z =  44.22, h = 270.0 },
    { label = 'Integrity Way',          x = -142.6, y = -635.8, z =  37.00, h = 180.0 },
    { label = 'Capital Blvd',           x =   -7.4, y = -743.8, z =  32.80, h = 90.0  },
    { label = 'South Mo Milton',        x =  218.6, y = -587.4, z =  43.00, h = 90.0  },
    { label = 'San Andreas Ave',        x =  332.8, y = -526.4, z =  43.60, h = 0.0   },
    { label = 'Little Bighorn Ave',     x =  398.4, y = -866.8, z =  29.53, h = 270.0 },
    { label = 'Fenwell Place',          x =  120.4, y = -884.8, z =  30.32, h = 90.0  },
    { label = 'Olympic Fwy South',      x =  172.4, y =-1038.6, z =  29.38, h = 270.0 },
    { label = 'Bay City Avenue',        x =  435.4, y = -987.4, z =  30.69, h = 250.0 },
    { label = 'Roy Lowenstein Blvd',    x = -465.4, y = -865.8, z =  31.10, h = 90.0  },
    -- ── ROCKFORD / VINEWOOD ───────────────────────────────
    { label = 'Vinewood Blvd Est',      x =  -92.4, y =  246.8, z =  97.90, h = 180.0 },
    { label = 'Hawick Avenue S',        x = -351.8, y =   52.4, z =  47.80, h = 90.0  },
    { label = 'Dorset Drive S',         x = -697.4, y =  274.2, z =  83.80, h = 270.0 },
    { label = 'North Rockford Dr',      x = -751.8, y =  452.4, z = 100.00, h = 90.0  },
    -- ── LITTLE SEOUL / VESPUCCI ───────────────────────────
    { label = 'Vespucci Canals',        x =-1182.4, y = -781.8, z =  17.32, h = 90.0  },
    { label = 'Del Perro Freeway',      x =-1672.4, y = -961.8, z =  13.10, h = 90.0  },
    { label = 'West Eclipse Blvd S',    x =-1040.6, y = -256.8, z =  37.76, h = 0.0   },
    -- ── AEROPORT (accessible en taxi) ────────────────────
    { label = 'Aeroport LSIA T1',       x =-1038.4, y =-2733.4, z =  20.17, h = 270.0 },
    { label = 'Aeroport LSIA T2',       x = -794.8, y =-2901.4, z =  13.94, h = 180.0 },
    -- ── SOUTH LS ──────────────────────────────────────────
    { label = 'Strawberry Ave',         x =  104.8, y =-1946.4, z =  20.78, h = 0.0   },
    { label = 'Popular Street',         x =  835.8, y =-1288.4, z =  28.30, h = 270.0 },
    { label = 'Carson Ave S',           x =  651.8, y =-1135.4, z =  22.43, h = 90.0  },
    { label = 'Fudge Lane',             x =  757.4, y = -603.8, z =  30.00, h = 180.0 },
    -- ── EAST LS ───────────────────────────────────────────
    { label = 'Dutch London Street',    x =  979.8, y = -727.4, z =  57.84, h = 270.0 },
    { label = 'Carson Ave E',           x =  651.8, y =-1004.6, z =  22.43, h = 90.0  },
    { label = 'Mirror Park Blvd',       x = 1171.4, y = -516.8, z =  66.95, h = 180.0 },
    -- ── SANDY SHORES (accessible par route) ──────────────
    { label = 'Sandy Shores Main St',   x = 1851.4, y = 3682.6, z =  33.32, h = 270.0 },
    { label = 'Harmony Blvd',           x =  544.8, y = 2667.4, z =  42.06, h = 270.0 },
    { label = 'Grapeseed Ave',          x = 1696.4, y = 4838.6, z =  42.06, h = 270.0 },
    { label = 'Paleto Bay Main',        x = -270.4, y = 6231.8, z =  31.48, h = 90.0  },
}

Config.NpcModels = {
    'a_m_m_business_01', 'a_f_m_business_02',
    'a_m_y_business_01', 'a_f_y_business_02',
    'a_m_m_tourist_01',  'a_f_m_tourist_01',
    'a_m_y_hipster_01',  'a_f_y_shoppers_01',
    'a_m_m_skidrow_01',  'a_f_y_tourist_01',
}
