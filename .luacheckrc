unused_args = false
allow_defined_top = true
max_line_length = false

exclude_files = {
    './scripts',
    './bin',
    './logs',
    './node_modules',
    './sounds',
    './textures',
    './models',
    './docs',
    './locale',
    './types',
    './assets',
}

globals = {
    'x_farming',
    'mobs',
    'hbhunger',
    'creative',
    'dungeon_loot',
    'farming',
    'x_obsidianmese'
}

read_globals = {
    'DIR_DELIM', 'INIT',

    'minetest',
    core = {
        other_fields = true,
        fields = {
            registered_abms = {
                read_only = false,
                other_fields = true,
            }
        }
    },
    'dump', 'dump2',

    'Raycast',
    'Settings',
    'PseudoRandom',
    'PerlinNoise',
    'VoxelManip',
    'SecureRandom',
    'VoxelArea',
    'PerlinNoiseMap',
    'PcgRandom',
    'ItemStack',
    'AreaStore',

    'vector',
    'unpack',

    table = {
        fields = {
            'copy',
            'indexof',
            'insert_all',
            'key_value_swap',
            'shuffle',
        }
    },

    string = {
        fields = {
            'split',
            'trim',
        }
    },

    math = {
        fields = {
            'hypot',
            'sign',
            'factorial',
            'round',
        }
    },

    'stairs',
    'default',
    'mcl_farming',
    'mcl_potions',
    'hunger_ng',
    'mcl_stairs',
    'hunger',
    'stamina',
    'mcl_hunger',
    'mcl_mobs',
    'playerphysics',
    'player_monoids',
    'pova',
    'mcl_sprint'
}
