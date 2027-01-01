class CfgVehicles {
    class PCLASS(Base);
    class CLASS(Base): PCLASS(Base) {
        displayName = "National Police";
        editorSubcategory = QGCLASS(police);
        @Primary({
            "pointers": {
                "acc_flashlight": 1,
            },
        });
        @Secondary({
            "pointers": {
                "acc_flashlight_pistol": 1,
            },
        });
        @Headgear({
            "H_Watchcap_blu_hsless": 10,
            "H_Watchcap_blu_hs": 5,
            "": 3,
        });
        @Uniforms({
            "variants": {
                "eou_gorka_1": 1,
            },
            "packs": [
                "rifleman_medical",
            ],
        });
        @Vests({
            "variants" : {
                "V_TacVest_blk_POLICE": 1,
            },
            "packs": [
                "t4_standard",
                "police_standard"
            ],
        });
        @Assigned(Military);
    };
    class CLASS(Rifleman): CLASS(Base) {
        @Role(Rifleman);
        #include "..\weapons\rifle.hpp"
    };
    class CLASS(RiflemanCarabine): CLASS(Base) {
        @Role(Hidden);
        #include "..\weapons\rifle.hpp"
    };
    class CLASS(TeamLeader): CLASS(RiflemanCarabine) {
        @Role(TeamLeader);
    };
    class CLASS(RiflemanPistol): CLASS(Base) {
        @Role(Pistol);
        #include "..\weapons\pistol.hpp"
    };
    class CLASS(RiflemanSMG): CLASS(Base) {
        @Role(SMG);
        #include "..\weapons\pdw.hpp"
    };
    class CLASS(Breacher): CLASS(RiflemanPistol) {
        @Role(Breacher);
        #include "..\..\police\weapons\shotgun.hpp"
    };
};
