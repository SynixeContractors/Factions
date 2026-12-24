class CfgVehicles {
    @Vehicles({
        "faction": "t2_opfor",
        "side": "OPFOR",
        "camo": "GreenHex",
        "vehicles": [
            "XM_GMG_High",
            "XM_GMG_Low",
            "XM_HMG_High",
            "XM_HMG_Low",
            "Radar02",
            "SAM02",
            "T14",
            "T14_RCWS",
            "T100",
            "T100_SPG",
            "Otokar",
            "Otokar_HMG",
            "Otokar_RCWS",
            "BM2_AA",
            "BM2_IFV2",
            "BM2_IFV1",
            "Karatel",
            "Karatel_HMG",
            "Karatel_GMG",
            "Typhoon_Bench",
            "Typhoon_Covered",
            "Typhoon_Cargo",
            "Typhoon_Fuel",
            "Typhoon_Ammo",
            "Typhoon_Device",
            "Typhoon_Repair",
            "Typhoon_Medical",
            "Ka54",
            "Orca",
            "OrcaAR",
            "OrcaR",
            "OrcaArmed",
            "Taru",
            "Taru_Ammo",
            "Taru_Bench",
            "Taru_Container",
            "Taru_Fuel",
            "Taru_Medevac",
            "Taru_Repair",
            "Taru_Covered",
            "Yak130",
            "UGV",
            "UGV_RCWS",
            "Mk6Mortar",
        ],
    });
    @Vehicles({
        "faction": "t2_opfor",
        "side": "OPFOR",
        "camo": "CamoGreenHex",
        "vehicles": [
            "SU75",
            "SU75_Stealth",
        ],
    });
    @Vehicles({
        "faction": "t2_opfor",
        "side": "OPFOR",
        "camo": "Opfor",
        "vehicles": [
            "Shahpar",
            "CH3A",
        ],
    });

    class PCLASS(Base);
    class CLASS(Base): PCLASS(Base) {
        displayName = "Navarre Base Army Combat";
        editorSubcategory = QGCLASS(army_combat);
        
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
                "JCA_V_CarrierRigKBT_01_CQB_olive_F": 2,
                "JCA_V_CarrierRigKBT_01_combat_olive_F": 1,
            },
            "packs": [
                "t2_standard",
                "military_standard",
            ],
        });

        #include "..\weapons\Rifleman.hpp"

        @Primary({
            "muzzles": {
                "": 4,
                "muzzle_snds_58_blk_F": 1,
            },
            "pointers": {
                "ACE_DBAL_A3_Green": 1,
            },
        });

        @Secondary({
            "weapons": {
                "": 0.6,
                "hgun_Pistol_heavy_01_black_F": {
                    "probability": 0.4,
                    "magazinesVest": {
                        "11Rnd_45ACP_Mag": 3,
                    },
                },
            },
        });

        @Headgear({
            "H_HelmetSpecter_cover_uhex_F": 2,
            "H_HelmetSpecter_cover_ghex_F": 1,
            "H_HelmetSpecter_headset_F": 1,
        });

        @Facewear({
            "JCA_G_balaclava_01_glasses_black_F": 1,
            "JCA_G_balaclava_01_glasses_olive_F": 1,
            "JCA_G_FaceMask_01_olive_F": 1,
            "JCA_G_FaceMask_01_glasses_olive_F": 1,
            "JCA_G_FaceMask_01_black_F": 1,
            "JCA_G_FaceMask_01_glasses_black_F": 1,
            "JCA_G_Glasses_Tactical_tinted_black_F": 1,
        });

        @Assigned(Military);
    };

    class CLASS(Rifleman): CLASS(Base) {
        @Role(Rifleman);

        @Launchers({
            "weapons": {
                "": 0.7,
                "launch_NLAW_F": {
                    "probability": 0.3, 
                    "loadedPrimary": "NLAW_F",
                },
            },
        });
    };

    class CLASS(SquadLeader): CLASS(Base) {
        @Role(SquadLeader);

        #include "..\weapons\Rifleman.hpp"

        #include "..\weapons\Secondary.hpp"
    };

    class CLASS(TeamLeader): CLASS(SquadLeader) {
        @Role(TeamLeader);

        #include "..\weapons\TeamLeader.hpp"
    };

    class CLASS(Autorifleman): CLASS(Base) {
        @Role(Autorifleman);

        #include "..\weapons\Autorifleman.hpp"
        #include "..\weapons\Secondary.hpp"
        
        @Backpacks({
            "variants": {
                "B_AssaultPack_rgr": 1,
            },
        });

    };

    class CLASS(Machinegunner): CLASS(Autorifleman) {
        @Role(Machinegunner);

        #include "..\weapons\Machinegunner.hpp"
        #include "..\weapons\Secondary.hpp"
    };

    class CLASS(AsstMachinegunner): CLASS(Base) {
        @Role(AsstMachinegunner);

        @Backpacks({
            "variants": {
                "B_AssaultPack_rgr": 1,
            },
            "magazines": {
                "150Rnd_93x64_Mag": 3,
            },
        });
    };

    class CLASS(Marksman): CLASS(Base) {
        @Role(Marksman);

        #include "..\weapons\Marksman.hpp"
        #include "..\weapons\Secondary.hpp"
    };

    class CLASS(Medic): CLASS(Base) {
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

    class CLASS(RiflemanMAT): CLASS(Base) {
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
                "B_Kitbag_rgr": 1,
            },
        });
    };

    class CLASS(RiflemanAA): CLASS(Base) {
        @Role(RiflemanAA);

        @Launchers({
            "weapons": {
                "launch_O_Titan_ghex_F": {
                    "magazinesBackpack": {
                        "Titan_AA": 2,
                    },
                },
            },
        });

        @Backpacks({
            "variants": {
                "B_Kitbag_rgr": 1,
            },
        });
    };

    class CLASS(RiflemanHAT): CLASS(Base) {
        @Role(RiflemanHAT);

        @Launchers({
            "weapons": {
                "launch_O_Titan_short_ghex_F": {
                    "magazinesBackpack": { 
                        "Titan_AT": 2,
                    },
                },
            },
        });

        @Backpacks({
            "variants": {
                "B_Kitbag_rgr": 1,
            },
        });
    };

    class CLASS(RadioOperator): CLASS(Base) {
        @Role(RadioOperator);

        @Backpacks({
            "variants": {
                "B_RadioBag_01_oucamo_F": 1,
            },
        });
    };

    class CLASS(Engineer): CLASS(Base) {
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

    class CLASS(Demolitions): CLASS(Base) {
        @Role(Demolitions);

        @Backpacks({
            "variants": {
                "B_Carryall_oucamo": 1,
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

    class CLASS(Crewman): CLASS(Base) {
        @Role(Crewman);

        #include "..\weapons\Crewman.hpp"
        #include "..\weapons\Secondary.hpp"

        @Vests({
            "variants": {
                "JCA_V_CarrierRigKBT_01_crew_olive_F": 1
            },
            "packs": [
                "t2_standard",
            ],
        });

        @Headgear({
            "H_HelmetCrew_I": 1,
        });
    };

    class CLASS(HeliPilot): CLASS(Crewman) {
        @Role(HeliPilot);

        @Headgear({
            "H_PilotHelmetHeli_I_E_visor_up": 0.2,
            "H_PilotHelmetHeli_I_E": 0.4,
            "H_CrewHelmetHeli_I_E": 0.4,
        });
    };
};
