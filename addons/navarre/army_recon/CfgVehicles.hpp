class CfgVehicles {
    @Vehicles({
        "faction": "t2_opfor",
        "side": "OPFOR",
        "camo": "CSAT_Pacific",
        "vehicles": [
            "Ram",
            "Ram_Covered",
            "Ram_Comms",
            "Ram_Fuel",
        ],
    });

    class PCLASS(Base);
    class CLASS(Base): PCLASS(Base) {
        displayName = "Navarre Base Army Recon";
        editorSubcategory = QGCLASS(army_recon);
        
        @Uniforms({
            "variants": {
                "Aegis_U_O_LightCombatFatigues_urb_F": 1,
            },
            "packs": [
                "rifleman_medical",
            ],
        });

        @Vests({
            "variants": {
                "V_SmershVest_01_F": 1,
                "V_SmershVest_01_radio_F": 1,
            },
            "packs": [
                "t2_standard",
                "military_standard",
            ],
        });

        @Headgear({
            "JCA_H_Boonie_01_headset_olive_F": 1,
            "JCA_H_Boonie_01_olive_F": 1,
            "JCA_H_Beanie_01_headset_olive_F": 1,
            "JCA_H_Beanie_01_olive_F": 1,
            "JCA_H_Headset_Combat_01_olive_F": 1,
        });

        @Facewear({
            "JCA_G_balaclava_01_olive_F": 1,
            "JCA_G_balaclava_01_glasses_olive_F": 1,
        });

        @Binoculars({
            "weapons": {
                "Binocular": 1,
            }
        });

        @Assigned(Military);
    };

    class CLASS(Rifleman): CLASS(Base) {
        @Role(Rifleman);

        #include "..\weapons\Rifleman.hpp"

        @Primary({
            "muzzles": {
                "": 1,
                "muzzle_snds_58_ghex_F": 2,
            },
            "pointers": {
                "ACE_DBAL_A3_Green": 1,
            },
        });
    };

    class CLASS(SquadLeader): CLASS(Rifleman) {
        @Role(SquadLeader);

        #include "..\weapons\Secondary.hpp"

        @Binoculars({
            "weapons": {
                "Rangefinder": 1,
            }
        });
    };

    class CLASS(TeamLeader): CLASS(SquadLeader) {
        @Role(TeamLeader);

        #include "..\weapons\TeamLeader.hpp"

        @Primary({
            "muzzles": {
                "": 1,
                "muzzle_snds_58_ghex_F": 1,
            },
            "pointers": {
                "ACE_DBAL_A3_Green": 1,
            },
        });
    };

    class CLASS(Autorifleman): CLASS(Base) {
        @Role(Autorifleman);

        #include "..\weapons\Autorifleman.hpp"

        @Primary({
            "muzzles": {
                "muzzle_snds_58_ghex_F": 1,
            },
            "pointers": {
                "ACE_DBAL_A3_Green": 1,
            },
        });
    };

    class CLASS(Marksman): CLASS(Base) {
        @Role(Marksman);

        #include "..\weapons\Marksman.hpp"
        #include "..\weapons\Secondary.hpp"

        @Primary({
            "muzzles": {
                "muzzle_snds_65_TI_ghex_F": 1,
            },
            "pointers": {
                "ACE_DBAL_A3_Green": 1,
            },
        });

        @Binoculars({
            "weapons": {
                "Rangefinder": 1,
            }
        });
    };

    class CLASS(Medic): CLASS(Rifleman) {
        @Role(Medic);

        @Backpacks({
            "variants": {
                "tacs_Backpack_Kitbag_Medic_Green": 1,
            },
            "packs": [
                "t2_t3_medic",
            ],
        });
    };

    class CLASS(RiflemanMAT): CLASS(Rifleman) {
        @Role(RiflemanMAT);

        @Launchers({
            "weapons": {
                "launch_RPG32_ghex_F": {
                    "magazinesBackpack": {
                        "RPG32_F": 2,
                        "RPG32_HE_F": 1,
                    },
                },
            },
        });

        @Backpacks({
            "variants": {
                "B_AssaultPack_rgr": 1,
            },
        });
    };

    class CLASS(RadioOperator): CLASS(Rifleman) {
        @Role(RadioOperator);

        @Backpacks({
            "variants": {
                "B_RadioBag_01_oucamo_F": 1,
            },
        });
    };

    class CLASS(Engineer): CLASS(Rifleman) {
        @Role(Engineer);

        @Backpacks({
            "variants": {
                "B_AssaultPackSpec_rgr": 1,
            },
            "packs": [
                "engineer",
            ],
        });
    };

    class CLASS(Demolitions): CLASS(Rifleman) {
        @Role(Demolitions);

        @Backpacks({
            "variants": {
                "B_AssaultPackSpec_rgr": 1,
            },
            "packs": [
                "eod",
                "demo",
            ],
        });

        @Secondary({
            "weapons": {
                "ACE_VMH3": {},
            },
        });
    };

    class CLASS(Spotter): CLASS(Rifleman) {
        @Role(Spotter);
        
        @Primary({
            "optics": {
                "optic_DMS_ghex_F": 1,
            },
            "muzzles": {
                "muzzle_snds_58_ghex_F": 1,
            },
        });

        @Binoculars({
            "weapons": {
                "Rangefinder": 1,
            }
        });
    };

    class CLASS(Sniper): CLASS(Spotter) {
        @Role(Sniper);

        #include "..\weapons\Sniper.hpp"
        #include "..\weapons\Secondary.hpp"

        @Secondary({
            "muzzles": {
                "muzzle_snds_acp": 1,
            },
        });
    };
};
