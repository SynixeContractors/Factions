class CfgVehicles {
    class GCLASS(Base_OPFOR);

    class CLASS(Base): GCLASS(Base_OPFOR) {
        faction = QCLASS(t3_opfor);
        displayName = FACTION_NAME;
        @Identity(Krasnovia); //fixme
        @Templated();
    };
    #include "CfgVehicles_Uniform.hpp"
};
