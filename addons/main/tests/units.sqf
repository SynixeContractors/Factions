#include "..\script_component.hpp"
/*
 * Checks that every unit and group a faction addon defines is set up for the editor and Zeus:
 * its faction exists and is on the same side, its editor subcategory exists, it has a role name,
 * and group members are on the group's side.
 *
 * One test is registered per faction addon.
 */

// The addon that first defined a class, if it is part of Synixe Factions
synixe_factions_test_fnc_unitsOwner = {
    params ["_config"];
    private _addons = configSourceAddonList _config;
    if (_addons isEqualTo []) exitWith { "" };
    private _addon = _addons select 0;
    ["", _addon] select (_addon select [0, 16] == "synixe_factions_")
};

synixe_factions_test_unitsByAddon = createHashMap;
{
    if (getNumber (_x >> "scope") < 1) then { continue };
    private _addon = [_x] call synixe_factions_test_fnc_unitsOwner;
    if (_addon != "") then {
        (synixe_factions_test_unitsByAddon getOrDefaultCall [_addon, { [] }, true]) pushBack _x;
    };
} forEach ("true" configClasses (configFile >> "CfgVehicles"));

// [side config, group] per addon, CfgGroups >> side >> faction >> category >> group
synixe_factions_test_groupsByAddon = createHashMap;
{
    private _sideCfg = _x;
    {
        {
            {
                private _addon = [_x] call synixe_factions_test_fnc_unitsOwner;
                if (_addon != "") then {
                    (synixe_factions_test_groupsByAddon getOrDefaultCall [_addon, { [] }, true]) pushBack _x;
                };
            } forEach ("true" configClasses _x);
        } forEach ("true" configClasses _x);
    } forEach ("true" configClasses _sideCfg);
} forEach ("true" configClasses (configFile >> "CfgGroups"));

synixe_factions_test_fnc_units = {
    params ["_addon"];
    private _problems = [];

    if !(_addon regexMatch "synixe_factions_[a-z0-9_]+") then {
        _problems pushBack format ["CfgPatches class `%1` is not a lower case addon name, is a macro not defined?", _addon];
    };
    {
        if !(isClass (configFile >> "CfgVehicles" >> _x)) then {
            _problems pushBack format ["CfgPatches units[] has `%1`, which does not exist", _x];
        };
    } forEach getArray (configFile >> "CfgPatches" >> _addon >> "units");

    {
        private _cfg = _x;
        private _class = configName _cfg;
        // scope 1 classes are templates for the faction's units
        if (getNumber (_cfg >> "scope") < 2) then { continue };
        // Backpacks and items on the ground are CfgVehicles too
        if !(_class isKindOf ["AllVehicles", configFile >> "CfgVehicles"]) then { continue };
        private _faction = getText (_cfg >> "faction");
        private _factionCfg = configFile >> "CfgFactionClasses" >> _faction;
        if (!isClass _factionCfg) then {
            _problems pushBack format ["%1: faction `%2` does not exist", _class, _faction];
        } else {
            if (isNumber (_factionCfg >> "side") && {getNumber (_factionCfg >> "side") != getNumber (_cfg >> "side")}) then {
                _problems pushBack format ["%1: side %2 is not the side of faction `%3` (%4)", _class, getNumber (_cfg >> "side"), _faction, getNumber (_factionCfg >> "side")];
            };
        };
        private _subcategory = getText (_cfg >> "editorSubcategory");
        if (_subcategory != "" && {!isClass (configFile >> "CfgEditorSubcategories" >> _subcategory)}) then {
            _problems pushBack format ["%1: editor subcategory `%2` does not exist", _class, _subcategory];
        };
        if (getNumber (_cfg >> "scope") == 2 && {_class isKindOf ["CAManBase", configFile >> "CfgVehicles"]} && {getText (_cfg >> "displayName") in ["", "Unknown"]}) then {
            _problems pushBack format ["%1: has no role name", _class];
        };
    } forEach (synixe_factions_test_unitsByAddon getOrDefault [_addon, []]);

    {
        private _group = _x;
        private _side = getNumber (_group >> "side");
        private _faction = getText (_group >> "faction");
        if (_faction != "" && {!isClass (configFile >> "CfgFactionClasses" >> _faction)}) then {
            _problems pushBack format ["group %1: faction `%2` does not exist", configName _group, _faction];
        };
        {
            private _vehicle = configFile >> "CfgVehicles" >> getText (_x >> "vehicle");
            if (isClass _vehicle && {isNumber (_x >> "side")} && {getNumber (_x >> "side") != getNumber (_vehicle >> "side")}) then {
                _problems pushBackUnique format ["group %1: `%2` is side %3, but listed as side %4", configName _group, configName _vehicle, getNumber (_vehicle >> "side"), getNumber (_x >> "side")];
            };
        } forEach ("isText (_x >> 'vehicle')" configClasses _group);
    } forEach (synixe_factions_test_groupsByAddon getOrDefault [_addon, []]);

    _problems
};

{
    private _addon = configName _x;
    if (_addon select [0, 16] != "synixe_factions_") then { continue };
    [
        format ["%1 units", _addon select [16]],
        compile format ["
            private _problems = ['%1'] call synixe_factions_test_fnc_units;
            [_problems, [], _problems joinString endl] call hemtt_fnc_assertEq;
        ", _addon]
    ] call hemtt_fnc_test;
} forEach ("true" configClasses (configFile >> "CfgPatches"));
