#include "..\script_component.hpp"
/*
 * Checks that every class a faction references exists in the loaded mods:
 * gear on units (containers, weapons, attachments, headgear, facewear, assigned items, packs),
 * magazines being usable in the weapon they are given for, vehicle crews and group members.
 *
 * One test is registered per faction addon, listing everything that is missing in it.
 */

// The addon that first defined a class, if it is part of Synixe Factions
synixe_factions_test_fnc_owner = {
    params ["_config"];
    private _addons = configSourceAddonList _config;
    if (_addons isEqualTo []) exitWith { "" };
    private _addon = _addons select 0;
    ["", _addon] select (_addon select [0, 16] == "synixe_factions_")
};

// Every magazine any muzzle of a weapon accepts, in lower case
synixe_factions_test_compatible = createHashMap;
synixe_factions_test_fnc_compatible = {
    params ["_weapon"];
    synixe_factions_test_compatible getOrDefaultCall [toLower _weapon, {
        private _cfg = configFile >> "CfgWeapons" >> _weapon;
        private _magazines = compatibleMagazines _weapon;
        {
            private _muzzle = [_cfg >> _x, _cfg] select (_x == "this");
            _magazines append getArray (_muzzle >> "magazines");
            {
                private _well = configFile >> "CfgMagazineWells" >> _x;
                {
                    _magazines append getArray _x;
                } forEach configProperties [_well, "isArray _x", true];
            } forEach getArray (_muzzle >> "magazineWell");
        } forEach getArray (_cfg >> "muzzles");
        _magazines = _magazines apply { toLower _x };
        _magazines arrayIntersect _magazines
    }, true]
};

// Every problem found in an addon, as "class: problem"
synixe_factions_test_fnc_check = {
    params ["_addon"];
    private _problems = [];

    private _fnc_exists = {
        params ["_source", "_class", "_roots", "_what"];
        if (_class isEqualTo "") exitWith {};
        if (_roots findIf { isClass (configFile >> _x >> _class) } == -1) then {
            _problems pushBackUnique format ["%1: %2 `%3` does not exist", _source, _what, _class];
        };
    };
    // ["class", weight, "class", weight, ...]
    private _fnc_weighted = {
        params ["_source", "_list", "_roots", "_what"];
        for "_i" from 0 to (count _list - 1) step 2 do {
            [_source, _list select _i, _roots, _what] call _fnc_exists;
        };
    };
    // [["class", count], ...]
    private _fnc_quantities = {
        params ["_source", "_list", "_roots", "_what"];
        {
            [_source, _x select 0, _roots, _what] call _fnc_exists;
        } forEach _list;
    };
    private _fnc_compatible = {
        params ["_source", "_weapon", "_magazine", "_compatible"];
        if (_magazine isEqualTo "" || {!isClass (configFile >> "CfgMagazines" >> _magazine)}) exitWith {};
        if !(toLower _magazine in _compatible) then {
            _problems pushBackUnique format ["%1: magazine `%2` can not be loaded in `%3`", _source, _magazine, _weapon];
        };
    };

    private _units = synixe_factions_test_units getOrDefault [_addon, []];

    {
        private _cfg = _x;
        private _class = configName _cfg;

        // Containers
        {
            _x params ["_container", "_roots"];
            [_class, getArray (_cfg >> format ["Synixe_%1", _container]), _roots, _container] call _fnc_weighted;
            [_class, getArray (_cfg >> format ["Synixe_%1Items", _container]), ["CfgWeapons", "CfgMagazines", "CfgGlasses"], _container + " item"] call _fnc_quantities;
            [_class, getArray (_cfg >> format ["Synixe_%1Magazines", _container]), ["CfgMagazines"], _container + " magazine"] call _fnc_quantities;
            {
                private _pack = _x;
                private _items = [_pack, true] call FUNC(packItems);
                private _magazines = [_pack, false] call FUNC(packItems);
                // An unknown pack matches no case
                if (isNil "_items" || {isNil "_magazines"} || {!(_items isEqualType [])} || {!(_magazines isEqualType [])}) then {
                    _problems pushBackUnique format ["%1: pack `%2` does not exist", _class, _pack];
                    continue;
                };
                [format ["%1 (pack %2)", _class, _pack], _items, ["CfgWeapons", "CfgGlasses"], "item"] call _fnc_quantities;
                [format ["%1 (pack %2)", _class, _pack], _magazines, ["CfgMagazines"], "magazine"] call _fnc_quantities;
            } forEach getArray (_cfg >> format ["Synixe_%1Packs", _container]);
        } forEach [
            ["uniform", ["CfgWeapons"]],
            ["vest", ["CfgWeapons"]],
            ["backpack", ["CfgVehicles"]]
        ];

        // Weapons, [["weapon", weight, [[uniform mags], [vest mags], [backpack mags], "loaded", "loaded secondary"]], ...]
        {
            private _slot = _x;
            {
                _x params [["_weapon", ""], "", ["_data", [], [[]]]];
                _data params [["_uniformMags", []], ["_vestMags", []], ["_backpackMags", []], ["_loaded", ""], ["_loadedSecondary", ""]];
                private _magazines = [_uniformMags, _vestMags, _backpackMags];
                [_class, _weapon, ["CfgWeapons"], _slot] call _fnc_exists;
                {
                    [_class, _x, ["CfgMagazines"], _slot + " magazine"] call _fnc_quantities;
                } forEach _magazines;
                [_class, _loaded, ["CfgMagazines"], _slot + " magazine"] call _fnc_exists;
                [_class, _loadedSecondary, ["CfgMagazines"], _slot + " magazine"] call _fnc_exists;

                // CBA disposable launchers load a fake magazine, the real one isn't in their lists
                private _compatible = [];
                if (isClass (configFile >> "CfgWeapons" >> _weapon)) then {
                    _compatible = [_weapon] call synixe_factions_test_fnc_compatible;
                };
                if (_compatible isNotEqualTo [] && {!isArray (configFile >> "CBA_DisposableLaunchers" >> _weapon)} && {!("cba_fakelaunchermagazine" in _compatible)}) then {
                    {
                        { [_class, _weapon, _x select 0, _compatible] call _fnc_compatible; } forEach _x;
                    } forEach _magazines;
                    [_class, _weapon, _loaded, _compatible] call _fnc_compatible;
                    [_class, _weapon, _loadedSecondary, _compatible] call _fnc_compatible;
                };
            } forEach getArray (_cfg >> format ["Synixe_%1", _slot]);
            {
                [_class, getArray (_cfg >> format ["Synixe_%1%2", _slot, _x]), ["CfgWeapons"], format ["%1 %2", _slot, toLower _x]] call _fnc_weighted;
            } forEach ["Optics", "Muzzles", "Bipods", "Pointers"];
        } forEach ["primary", "secondary", "launcher", "binocular"];

        [_class, getArray (_cfg >> "Synixe_headgear"), ["CfgWeapons"], "headgear"] call _fnc_weighted;
        [_class, getArray (_cfg >> "Synixe_facewear"), ["CfgGlasses"], "facewear"] call _fnc_weighted;
        {
            [_class, _x, ["CfgWeapons"], "assigned item"] call _fnc_exists;
        } forEach getArray (_cfg >> "Synixe_assignedItems");

        // Vehicles
        if (isText (_cfg >> "crew")) then {
            [_class, getText (_cfg >> "crew"), ["CfgVehicles"], "crew"] call _fnc_exists;
        };
    } forEach _units;

    {
        private _group = _x;
        {
            [configName _group, getText (_x >> "vehicle"), ["CfgVehicles"], "group member"] call _fnc_exists;
        } forEach ("isText (_x >> 'vehicle')" configClasses _group);
    } forEach (synixe_factions_test_groups getOrDefault [_addon, []]);

    _problems
};

// Find every class once, grouped by the addon that defined it
synixe_factions_test_units = createHashMap;
{
    private _addon = [_x] call synixe_factions_test_fnc_owner;
    if (_addon != "") then {
        (synixe_factions_test_units getOrDefaultCall [_addon, { [] }, true]) pushBack _x;
    };
} forEach ("true" configClasses (configFile >> "CfgVehicles"));

// CfgGroups >> side >> faction >> category >> group
synixe_factions_test_groups = createHashMap;
{
    {
        {
            {
                private _addon = [_x] call synixe_factions_test_fnc_owner;
                if (_addon != "") then {
                    (synixe_factions_test_groups getOrDefaultCall [_addon, { [] }, true]) pushBack _x;
                };
            } forEach ("true" configClasses _x);
        } forEach ("true" configClasses _x);
    } forEach ("true" configClasses _x);
} forEach ("true" configClasses (configFile >> "CfgGroups"));

{
    private _addon = configName _x;
    if (_addon select [0, 16] != "synixe_factions_") then { continue };
    [
        _addon select [16],
        compile format ["
            private _problems = ['%1'] call synixe_factions_test_fnc_check;
            [_problems, [], _problems joinString endl] call hemtt_fnc_assertEq;
        ", _addon]
    ] call hemtt_fnc_test;
} forEach ("true" configClasses (configFile >> "CfgPatches"));
