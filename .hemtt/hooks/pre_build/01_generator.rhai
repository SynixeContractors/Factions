// Add HEMTT_VFS to global::
const HEMTT_VFS = HEMTT_VFS;

fn is_config(file) {
    let ext = file.file_ext();
    ext == "hpp" || ext == "cpp"
}

fn get_config(folder) {
    let children = [];
    let files = folder.list();
    for file in files {
        if file.is_dir() {
            children.append(get_config(file));
        } else {
            if is_config(file) {
                children.push(file);
            }
        }
    }
    return children;
}

fn strip_comments(line) {
    let in_string = false;
    let prev_char = "";
    let index = 0;
    while index < line.len() {
        let char = line[index];
        if char == '"' && prev_char != "\\" {
            in_string = !in_string;
        }
        if !in_string {
            if char == "/" && index + 1 < line.len() && line[index + 1] == "/" {
                let line = line.sub_string(0, index);
                line.trim();
                return line;
            }
        }
        prev_char = char;
        index += 1;
    }
    line.trim();
    return line;
}

fn load_json(filename) {
    return parse_json(global::HEMTT_VFS.join("generator/" + filename + ".json").open_file().read());
}

fn parse_json_array(json_str) {
    // Manually parse a JSON array like ["item1", "item2", "item3"]
    let result = [];
    let in_string = false;
    let current = "";
    let i = 0;
    
    // Skip opening [
    while i < json_str.len() && json_str[i] != '[' {
        i += 1;
    }
    i += 1;
    
    while i < json_str.len() {
        let char = json_str[i];
        
        if char == '[' {
            // Determine where the array ends, then recursively parse it
            let depth = 1;
            let array_str = "[";
            i += 1;
            while i < json_str.len() && depth > 0 {
                let char = json_str[i];
                array_str += char;
                if char == '[' {
                    depth += 1;
                } else if char == ']' {
                    depth -= 1;
                }
                i += 1;
            }
            if depth != 0 {
                fatal("Mismatched brackets in JSON array: " + json_str);
            }
            result.push(parse_json_array(array_str));
        } else if char == '"' {
            if in_string {
                // End of string
                current += "\"";
                result.push(current);
                current = "";
                in_string = false;
            } else {
                // Start of string
                current = "\"";
                in_string = true;
            }
        } else if in_string {
            current += char;
        } else if char == ']' {
            current.trim();
            if current != "" {
                result.push(current);
            }
            break;
        } else if char == ',' {
            current.trim();
            if current != "" {
                result.push(current);
            }
            current = "";
        } else if char == ' ' {
            // skip
        } else {
            current += char;
        }
        
        i += 1;
    }
    
    return result;
}

fn build_list(name, value, format) {
    let ret = "Synixe_" + name + "[] = {";
    if format == "probability" {
        for key in value.keys() {
            ret += "\"" + key + "\"," + value[key] + ",";
        }
    } else if format == "quantity" {
        for key in value.keys() {
            ret += "{\"" + key + "\"," + value[key] + "},";
        }
    } else if format == "string" || format == "array" {
        for item in value {
            ret += "\"" + item + "\",";
        }
    }
    ret += "};";
    return ret;
}

fn probability_list(name, value) {
    return build_list(name, value, "probability");
}

fn quantity_list(name, value) {
    return build_list(name, value, "quantity");
}

fn string_list(name, value) {
    return build_list(name, value, "string");
}

fn container(name, value) {
    // Variants
    let ret = "Synixe_" + name + "[] = {";
    if "variants" in value {
        let variants = value.variants;
        for v in variants.keys() {
            let probability = variants[v];
            ret += "\"" + v + "\"," + probability + ",";
        }
    } else {
        fatal(name + " macro requires variants argument");
    }
    ret += "};\n";

    if "items" in value {
        ret += quantity_list(name + "Items", value.items) + "\n";
    }

    if "magazines" in value {
        ret += quantity_list(name + "Magazines", value.magazines) + "\n";
    }

    if "packs" in value {
        for pack in value.packs {
            if !(pack in global::PACKS) {
                fatal("Unknown pack: " + pack);
            }
        }
        ret += string_list(name + "Packs", value.packs) + "\n";
    }

    return ret;
}

fn weapon(name, value) {
    let ret = "";
    if "weapons" in value {
        ret = "Synixe_" + name + "[] = {";
        for weapon in value.weapons.keys() {
            let data = value.weapons[weapon];
            if type_of(data) == "map" {
                let probability = 1;
                if "probability" in data {
                    probability = data.probability;
                }
                ret += "{\"" + weapon + "\"," + probability + ",{";
                for container in ["magazinesUniform", "magazinesVest", "magazinesBackpack"] {
                    if container in data {
                        ret += "{";
                        let mags = data[container];
                        for mag in mags.keys() {
                            let qty = mags[mag];
                            ret += "{\"" + mag + "\"," + qty + "},";
                        }
                        ret += "},";
                    } else {
                        ret += "{},";
                    }
                }
                for magazine in ["loadedPrimary", "loadedSecondary"] {
                    if magazine in data {
                        let mag = data[magazine];
                        ret += "\"" + mag + "\",";
                    } else {
                        ret += "\"\",";
                    }
                }
                ret += "},";
            } else {
                ret += "{\"" + weapon + "\"," + data;
            }
            ret += "},";
        }
        ret += "};\n";
    }

    for attachment in ["Optics", "Muzzles", "Bipods", "Pointers"] {
        let key = to_lower(attachment);
        if key in value {
            ret += probability_list(name + attachment, value[key]) + "\n";
        }
    }
    
    return ret;
}

fn assigned(value) {
    let items = #{
        map: "ItemMap",
        compass: "ItemCompass",
        watch: "ItemWatch",
        radio: "",
        gps: "",
        nvg: "",
    };
    let preset = "Default";
    if type_of(value) == "array" {
        preset = value[0];
    } else if "preset" in value {
        preset = value.preset;
    }
    switch preset {
        "Default" => {}
        "Civilian" => {
            items.gps = "ItemSmartPhone";
        }
        "Military" => {
            items.radio = "ItemRadio";
            items.gps = "ItemGPS";
        }
        _ => {
            fatal("Unknown assigned preset: " + preset);
        }
    }
    let ret = "Synixe_assignedItems[] = {";
    for key in ["map", "gps", "radio", "compass", "watch", "nvg"] {
        if key in value {
            items[key] = value[key];
        }
        let v = items[key];
        ret += "\"" + v + "\",";
    }
    ret += "};\n";

    return ret;
}

fn groups(args, context) {
    if args.len() != 2 {
        fatal("Groups macro requires exactly 2 arguments");
    }
    let tier = args[0];
    let type = args[1];
    let match_type = type;
    if type.ends_with("_OPFOR") || type.ends_with("_BLUFOR") || type.ends_with("_INDEP") || type.ends_with("_CIV") {
        // remove side suffix
        let parts = type.split("_");
        match_type = "";
        for i in 0..parts.len() - 1 {
            if i > 0 {
                match_type += "_";
            }
            match_type += parts[i];
        }
    }
    // Groups belong to the faction class they are nested in, the tier only picks the templates
    let faction = to_lower(tier) + "_" + to_lower(context["group_side"]);
    if "group_faction" in context && context["group_faction"] != "" {
        faction = context["group_faction"];
    }
    let side = switch context["group_side"] {
        "BLUFOR" => 1,
        "OPFOR" => 0,
        "INDEP" => 2,
        "CIV" => 3,
        _ => {
            fatal("Unknown side: " + context["group_side"] + " in Groups macro with args: " + args);
        }
    };
    let id = tier + "_" + type;
    let ret = "class CLASS(" + id + ") {\n";
    if to_lower(match_type) == "special_forces" {
        ret += "name = \"Special Forces\";\n";
    } else {
        let parts = match_type.split("_");
        if parts.len() == 2 {
            ret += "name = \"" + parts[0] + " (" + parts[1] + ")\";\n";
        } else if parts.len() == 3 {
            ret += "name = \"" + parts[0] + " (" + parts[1] + ", " + parts[2] + ")\";\n";
        } else {
            ret += "name = \"" + match_type + "\";\n";
        }
    }
    let tier_file = to_lower(tier);
    if tier_file == "t2" || tier_file == "t3" {
        tier_file = "t2t3";
    }
    let group_source = load_json("groups/" + tier_file);
    for section in group_source.groups {
        let group_type = match_type;
        if !(group_type in section.types) {
            // might be an identity
            // this check could potentially be better for build time
            // if we load identities and check against them
            let parts = group_type.split("_");
            group_type = "";
            for i in 0..parts.len() - 1 {
                if i > 0 {
                    group_type += "_";
                }
                group_type += parts[i];
            }
        }
        if group_type in section.types {
            for group in section.groups {
                ret += "class CLASS(" + group.class + ")";
                if "parent" in group {
                    ret += ": CLASS(" + group.parent + ")";
                }
                ret += " {\n";
                ret += "scope = 2;\n";
                ret += "scopeCurator = 2;\n";
                ret += "side = " + side + ";\n";
                ret += "faction = QPCLASS(" + faction + ");\n";
                ret += "icon = \"" + section.icon + "\";\n";
                ret += "name = \"" + group.name + "\";\n";
                ret += "__COUNTER_RESET__\n";
                for unit in group.units {
                    ret += "GROUP_UNIT(CLASS(" + type + "_" + unit + ")," + side + ");\n";
                }
                ret += "};\n";
            }
        }
    }
    ret += "};\n";
    return ret;
}

// True for preprocessor expressions such as QGCLASS(foo) or QUOTE(CLASS2(A,B)),
// which are emitted as-is instead of being quoted
fn is_macro_call(value) {
    if type_of(value) != "string" || value.len() < 3 {
        return false;
    }
    let first = value[0];
    if !(first >= "A" && first <= "Z") || !value.ends_with(")") {
        return false;
    }
    let open = value.index_of('(');
    if open == -1 {
        return false;
    }
    for i in 0..open {
        let c = value[i];
        if !((c >= "A" && c <= "Z") || (c >= "0" && c <= "9") || c == "_") {
            return false;
        }
    }
    return true;
}

// True for an all-caps preprocessor define such as FACTION or SIDE_NUMBER
fn is_define(value) {
    if type_of(value) != "string" || value.len() == 0 || !(value[0] >= "A" && value[0] <= "Z") {
        return false;
    }
    for c in value.chars() {
        if !((c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_') {
            return false;
        }
    }
    return true;
}

fn config_value(value) {
    switch type_of(value) {
        "string" => {
            if is_macro_call(value) {
                return value;
            }
            let escaped = value;
            escaped.replace("\"", "\"\"");
            return "\"" + escaped + "\"";
        }
        "array" => {
            let items = [];
            for item in value {
                items.push(config_value(item));
            }
            return "{" + items.reduce(|sum, v| if sum == () { v } else { sum + "," + v }, ()) + "}";
        }
        "bool" => {
            return if value { "1" } else { "0" };
        }
        _ => { return "" + value; }
    }
}

// Flatten generator/vehicles.json ({category: {class: definition}}) into {class: {crew, camo}}
fn load_vehicles() {
    let vehicles = #{};
    let source = load_json("vehicles");
    for category in source.keys() {
        for class in source[category].keys() {
            if class in vehicles {
                fatal("Vehicle defined twice in vehicles.json: " + class);
            }
            let def = source[category][class];
            let entry = #{ crew: (), camo: true };
            switch type_of(def) {
                "string" => { entry.crew = def; }
                "()" => {}
                "map" => {
                    if "crew" in def { entry.crew = def.crew; }
                    if "camo" in def { entry.camo = def.camo; }
                }
                _ => { fatal("Invalid vehicles.json entry for " + class); }
            }
            vehicles[class] = entry;
        }
    }
    return vehicles;
}

// Wrap a name in the CLASS macro, applying an optional prefix / suffix (e.g. SIDE or NATION)
fn vehicle_class_name(name, prefix, suffix) {
    if prefix != () && suffix != () {
        return "CLASS3(" + prefix + "," + name + "," + suffix + ")";
    }
    if prefix != () {
        return "CLASS2(" + prefix + "," + name + ")";
    }
    if suffix != () {
        return "CLASS2(" + name + "," + suffix + ")";
    }
    return "CLASS(" + name + ")";
}

fn vehicle_unit(role, prefix, suffix) {
    if is_macro_call(role) {
        return role;
    }
    return "QUOTE(" + vehicle_class_name(role, prefix, suffix) + ")";
}

fn vehicle_camo(camo) {
    let list = [];
    switch type_of(camo) {
        "string" => { list.push(camo); list.push(1); }
        "array" => { for c in camo { list.push(c); list.push(1); } }
        "map" => { for c in camo.keys() { list.push(c); list.push(camo[c]); } }
        _ => { fatal("Invalid camo: " + camo); }
    }
    return list;
}

// @Vehicles({
//     "faction": "t3_opfor",      // QPCLASS(...) of this component, or a raw macro
//     "side": "OPFOR",            // BLUFOR, OPFOR, INDEP, CIV, a number, or a raw define
//     "camo": "Hex",              // optional: a texture name, list of names, or {name: weight}
//     "crew": "Rifleman",         // optional: replace every vehicle's crew, or map {"HeliPilot": "Pilot"}
//     "prefix": "SIDE",           // optional: CLASS2(prefix,Name) for classes and crew
//     "suffix": "NATION",         // optional: CLASS2(Name,suffix) for classes and crew
//     "properties": {...},        // optional: extra config properties for every vehicle
//     "vehicles": [
//         "Offroad_HMG",
//         {"class": "Ram", "camo": "ION", "editorPreview": "\\path\\to\\preview.jpg"},
//     ],
// });
//
// Vehicle entries are base classes from generator/vehicles.json, which also gives each
// one's default crew role and whether it accepts camo. An object entry can override
// "name" (the class name, defaults to "class"), "camo", "crew" (null for none) and
// "cargo" (list of roles, defaults to the crew), and any other key is emitted as a
// config property.
fn vehicles(args) {
    if type_of(args) != "map" {
        fatal("Vehicles macro requires an object argument");
    }
    for key in args.keys() {
        if !(key in ["faction", "side", "camo", "crew", "prefix", "suffix", "properties", "vehicles"]) {
            fatal("Unknown Vehicles option: " + key);
        }
    }
    if !("faction" in args) || !("vehicles" in args) {
        fatal("Vehicles macro requires faction and vehicles");
    }

    let prefix = if "prefix" in args { args.prefix } else { () };
    let suffix = if "suffix" in args { args.suffix } else { () };

    let faction = args.faction;
    if !is_macro_call(faction) && !is_define(faction) {
        faction = "QPCLASS(" + faction + ")";
    }

    let side = ();
    if "side" in args {
        side = switch args.side {
            "BLUFOR" => 1,
            "OPFOR" => 0,
            "INDEP" => 2,
            "CIV" => 3,
            _ => args.side,
        };
    }

    let declared = [];
    let ret = "";
    for entry in args.vehicles {
        let opts = #{};
        if type_of(entry) == "string" {
            opts["class"] = entry;
        } else if type_of(entry) == "map" && "class" in entry {
            opts = entry;
        } else {
            fatal("Invalid Vehicles entry: " + entry);
        }

        let base = opts["class"];
        if !(base in global::VEHICLES) {
            fatal("Unknown vehicle (add it to generator/vehicles.json): " + base);
        }
        let def = global::VEHICLES[base];
        let name = if "name" in opts { opts.name } else { base };

        let crew = def.crew;
        if crew != () && "crew" in args {
            if type_of(args.crew) == "map" {
                if crew in args.crew {
                    crew = args.crew[crew];
                }
            } else {
                crew = args.crew;
            }
        }
        if "crew" in opts {
            crew = opts.crew;
        }

        let camo = ();
        if def.camo && "camo" in args {
            camo = args.camo;
        }
        if "camo" in opts {
            camo = opts.camo;
        }

        // Guarded so the declaration is emitted once per config, even when the
        // macro is expanded repeatedly by @For / @ForSides or #include
        if !(base in declared) {
            let guard = "SYNIXE_VEHICLE_DECLARED_" + base;
            ret += "#ifndef " + guard + "\n#define " + guard + "\nclass GCLASS(" + base + ");\n#endif\n";
            declared.push(base);
        }
        ret += "class " + vehicle_class_name(name, prefix, suffix) + ": GCLASS(" + base + ") {\n";
        ret += "SCOPE_DLC;\n";
        ret += "faction = " + faction + ";\n";
        if side != () {
            ret += "side = " + side + ";\n";
        }
        if crew != () {
            ret += "crew = " + vehicle_unit(crew, prefix, suffix) + ";\n";
            let cargo = if "cargo" in opts { opts.cargo } else { [crew] };
            let units = [];
            for unit in cargo {
                units.push(vehicle_unit(unit, prefix, suffix));
            }
            ret += "typicalCargo[] = {" + units.reduce(|sum, v| if sum == () { v } else { sum + "," + v }, ()) + "};\n";
        }
        if camo != () {
            ret += "textureList[] = " + config_value(vehicle_camo(camo)) + ";\n";
        }
        let properties = #{};
        if "properties" in args {
            properties = args.properties;
        }
        for key in opts.keys() {
            if !(key in ["class", "name", "crew", "cargo", "camo"]) {
                properties[key] = opts[key];
            }
        }
        for key in properties.keys() {
            let value = properties[key];
            if type_of(value) == "array" {
                ret += key + "[] = " + config_value(value) + ";\n";
            } else {
                ret += key + " = " + config_value(value) + ";\n";
            }
        }
        ret += "};\n";
    }
    return ret;
}

fn build_name_list(name, names_array) {
    let ret = "class " + name + " {\n";
    for i in 0..names_array.len() {
        ret += "name" + i + " = \"" + names_array[i] + "\";\n";
    }
    ret += "};\n";
    return ret;
}

fn names(args) {
    if args.len() != 1 {
        fatal("Names macro requires exactly 1 argument");
    }
    let nationality = args[0];
    let names_source = load_json("names/" + to_lower(nationality));
    let ret = "class " + nationality + " {\n";
    ret += build_name_list("FirstNames", names_source.first_names);
    ret += build_name_list("LastNames", names_source.last_names);
    ret += "};\n";
    return ret;
}

fn format_value_for_config(value) {
    switch type_of(value) {
        "array" => {
            let arr_str = "{";
            for item in value {
                arr_str += "\"" + item + "\",";
            }
            return arr_str + "}";
        }
        "string" => {
            return "\"" + value + "\"";
        }
        _ => { return value; }
    }
}

fn overlay_properties(base, file, key) {
    let overlay = load_json(file);
    if !(key in overlay) {
        fatal("Key not found in " + file + ": " + key);
    }
    overlay = overlay[key];
    for key in overlay.keys() {
        if file == "identities" && (key == "displayName" || key == "generic") {
            continue;
        }
        base[key] = overlay[key];
    }
    let ret = "";
    for key in base.keys() {
        let value = base[key];
        let formatted_value = format_value_for_config(value);
        let key_name = key;
        if type_of(value) == "array" {
            key_name = key + "[]";
        }
        ret += key_name + " = " + formatted_value + ";";
    }
    return ret;
}

fn is_alphanumeric(char) {
    return (char >= "a" && char <= "z") || (char >= "A" && char <= "Z") || (char >= "0" && char <= "9");
}

fn get_side_data(side) {
    switch side {
        "BLUFOR" => { return #{SIDE: 1, UPPER: "BLUFOR", LOWER: "blufor", GROUP: "WEST"} }
        "OPFOR" => { return #{SIDE: 0, UPPER: "OPFOR", LOWER: "opfor", GROUP: "EAST"} }
        "INDEP" => { return #{SIDE: 2, UPPER: "INDEP", LOWER: "indep", GROUP: "INDEP"} }
        "CIV" => { return #{SIDE: 3, UPPER: "CIV", LOWER: "civ", GROUP: "CIV"} }
        _ => { fatal("Unknown side: " + side); }
    }
}

fn replace_placeholder(text, variables) {
    let result = "";
    let i = 0;
    while i < text.len() {
        if text[i] == "$" && i + 1 < text.len() {
            let key = "";
            let j = i + 1;
            while j < text.len() && (is_alphanumeric(text[j])) {
                key += text[j];
                j += 1;
            }
            if key in variables {
                result += variables[key];
            } else {
                fatal("Unknown placeholder: $" + key);
            }
            i = j;
        } else {
            result += text[i];
            i += 1;
        }
    }
    return result;
}

fn parse_macro_args(line) {
    let args_start = 0;
    let args = [];
    
    // Determine argument format and parse accordingly
    if line[args_start] == "{" {
        let json_end = line.index_of("});");
        if json_end == -1 {
            fatal("Macro does not have closing json brace: " + line);
        }
        args = parse_json(line.sub_string(args_start, json_end - args_start + 1));
    } else if line[args_start] == "[" {
        let json_end = line.index_of(")");
        if json_end == -1 {
            fatal("Macro does not have closing parenthesis: " + line);
        }
        args = parse_json_array(line.sub_string(args_start, json_end - args_start));
    } else {
        let args_end = line.index_of(')', args_start);
        if args_end == -1 {
            fatal("Macro does not have closing parenthesis: " + line);
        }
        for a in line.sub_string(args_start, args_end - args_start).split(",") {
            a.trim();
            if a != "" {
                args.push(a);
            }
        }
    }
    return args;
}

fn parse_macro(line, context) {
    if !line.starts_with("@") {
        fatal("Line does not start with @: " + line);
    }

    let name_end = line.index_of('(');
    if name_end == -1 {
        fatal("Macro does not have parentheses: " + line);
    }
    let name = line.sub_string(1, name_end - 1);
    name.trim();
    debug("Macro name: " + name);

    let args_start = name_end + 1;
    let args_line = line.sub_string(args_start);
    let args = parse_macro_args(args_line);
    debug("Macro args: " + args);

    let ret = "";

    switch name {
        "Templated" => {
            if args.len() != 0 {
                fatal("Templated macro requires no arguments");
            }
            ret = 
`
weapons[] = {"Throw","Put"};
respawnWeapons[] = {"Throw","Put"};
magazines[] = {};
respawnMagazines[] = {};
headgearList[] = {};
linkedItems[] = {};
respawnLinkedItems[] = {};
`;
            return ret;
        }
        "Role" => {
            if args.len() != 1 {
                fatal("Role macro requires exactly 1 argument");
            }
            let properties = #{
                scope: 2,
                scopeCurator: 2,
                role: "Rifleman",
                displayName: "Unknown",
                icon: "iconMan",
            };
            return overlay_properties(properties, "roles", args[0]);
        }
        "Identity" => {
            if args.len() != 1 {
                fatal("Identity macro requires exactly 1 argument");
            }
            let properties = #{
                identityTypes: ["HEAD_NATO","LanguageENG_F"],
                genericNames: "American",
            };
            return overlay_properties(properties, "identities", args[0]);
        }
        "Uniforms" => {
            return container("uniform", args);
        }
        "Vests" => {
            return container("vest", args);
        }
        "Backpacks" => {
            return container("backpack", args);
        }
        "Primary" => {
            return weapon("primary", args);
        }
        "Secondary" => {
            return weapon("secondary", args);
        }
        "Launchers" => {
            return weapon("launcher", args);
        }
        "Binoculars" => {
            return weapon("binocular", args);
        }
        "Headgear" => {
            return probability_list("headgear", args);
        }
        "Facewear" => {
            return probability_list("facewear", args);
        }
        "Assigned" => {
            return assigned(args);
        }
        "Groups" => {
            return groups(args, context);
        }
        "Names" => {
            return names(args);
        }
        "Vehicles" => {
            return vehicles(args);
        }
        "For" => {
            fatal("@For must be paired with @EndFor");
        }
        "ForSides" => {
            fatal("@ForSides must be paired with @EndFor");
        }
        _ => {
            fatal("Unknown macro name: " + name);
        }
    }
}

fn find_block(lines, line_index, target) {
    let for_body_start = line_index + 1;
    let for_body_end = for_body_start;
    while for_body_end < lines.len() {
        let check_line = lines[for_body_end];
        check_line.trim();
        if check_line.starts_with(target) {
            break;
        }
        for_body_end += 1;
    }
    
    if for_body_end >= lines.len() {
        fatal("Could not find " + target);
    }

    let body_lines = [];
    for i in for_body_start..for_body_end {
        body_lines.push(lines[i]);
    }
    return [body_lines, for_body_end];
}

fn parse_complete_macro(lines, start_index) {
    // Parse a macro that may span multiple lines, return [macro_text, end_index]
    let depth = 0;
    let macro_text = "";
    let line_index = start_index;
    
    while line_index < lines.len() {
        let macro_line = lines[line_index];
        let macro_line = strip_comments(macro_line);
        macro_line.trim();
        macro_text += macro_line;
        
        for char in macro_line.chars() {
            if char == '(' {
                depth += 1;
            } else if char == ')' {
                depth -= 1;
            }
        }
        
        if depth == 0 {
            break;
        }
        line_index += 1;
    }
    
    return [macro_text, line_index];
}

fn merge_variables(parent_vars, new_vars) {
    let merged = #{};
    for k in parent_vars.keys() {
        merged[k] = parent_vars[k];
    }
    for k in new_vars.keys() {
        merged[k] = new_vars[k];
    }
    return merged;
}

fn parse_for_items(raw_json) {
    let items = [];
    if raw_json == "Identities" {
        let identities = load_json("identities");
        for id in identities.keys() {
            if "generic" in identities[id] && identities[id].generic == false {
                continue;
            }
            let displayName = id;
            if "displayName" in identities[id] {
                displayName = identities[id].displayName;
            }
            items.push([id, displayName]);
        }
    } else {
        items = parse_json_array("[" + raw_json + "]");
    }
    return items;
}

fn build_item_variables(item) {
    let item_data = #{};
    if type_of(item) == "array" {
        for i in 0..item.len() {
            item_data["" + (i + 1)] = item[i];
        }
    } else {
        item_data["1"] = item;
    }
    return item_data;
}

// `class CLASS(t4_opfor) {` or `class CLASS(DOUBLES(t4,opfor)) {` to `t4_opfor`
fn faction_class_name(line) {
    if !line.starts_with("class CLASS(") || !line.ends_with(") {") {
        return "";
    }
    let name = line.sub_string(12, line.len() - 15);
    if name.starts_with("DOUBLES(") && name.ends_with(")") {
        name = name.sub_string(8, name.len() - 9);
        name.replace(",", "_");
    }
    name.replace(" ", "");
    return name;
}

fn process_block_iterations(block, parent_variables, iteration_items, iter_type) {
    let context = #{
    };
    return process_block_iterations(block, parent_variables, iteration_items, iter_type, context);
};
fn process_block_iterations(block, parent_variables, iteration_items, iter_type, context) {
    let result = "";
    for item in iteration_items {
        // Build the variable map for this iteration
        let item_vars = #{};
        if iter_type == "ForSides" {
            item_vars = get_side_data(item);
        } else {
            item_vars = build_item_variables(item);
        }
        
        let merged_vars = merge_variables(parent_variables, item_vars);
        let processed_body = process_lines(block, 0, merged_vars, context);
        result += processed_body;
    }
    return result;
}

fn process_lines(lines, start_index, variables) {
    let context = #{
        group_side: "",
    };
    return process_lines(lines, start_index, variables, context);
};
fn process_lines(lines, start_index, variables, context) {
    let replacement = "";
    let index = start_index;
    while index < lines.len() {
        let line = lines[index];
        line.trim();

        if line == "class INDEP {" {
            context["group_side"] = "INDEP";
        } else if line == "class EAST {" {
            context["group_side"] = "OPFOR";
        } else if line == "class WEST {" {
            context["group_side"] = "BLUFOR";
        } else if line == "class CIV {" {
            context["group_side"] = "CIV";
        }
        
        if line.starts_with("@ForSides(") {
            // Parse @ForSides and get the sides to iterate
            let parsed = parse_complete_macro(lines, index);
            let macro_text = parsed[0];
            let end_index = parsed[1];
            
            let args_line = macro_text.sub_string(macro_text.index_of('(') + 1);
            let args = parse_macro_args(args_line);
            let block = find_block(lines, end_index, "@EndForSides");
            
            replacement += process_block_iterations(block[0], variables, args, "ForSides");
            index = block[1];
        } else if line.starts_with("@For(") {
            // Parse @For and get the items to iterate
            let parsed = parse_complete_macro(lines, index);
            let macro_text = parsed[0];
            let end_index = parsed[1];
            
            let args_start = macro_text.index_of('(') + 1;
            let args_end = macro_text.index_of(')');
            let raw_json = macro_text.sub_string(args_start, args_end - args_start);
            let items = parse_for_items(raw_json);
            let block = find_block(lines, end_index, "@EndFor");
            
            replacement += process_block_iterations(block[0], variables, items, "For", context);
            index = block[1];
        } else if line.starts_with("@") {
            // Parse and expand a standalone macro
            let parsed = parse_complete_macro(lines, index);
            let macro_text = parsed[0];
            let end_index = parsed[1];
            
            // Apply variable substitution to macro text before parsing
            let substituted_macro = replace_placeholder(macro_text, variables);
            replacement += parse_macro(substituted_macro, context) + "\n";
            index = end_index;
        } else {
            // Regular line - apply variable substitution
            let processed_line = replace_placeholder(line, variables);
            let trimmed_line = processed_line;
            trimmed_line.trim();
            if trimmed_line.contains("class ") {
                debug("Processing class line: " + trimmed_line);
            }
            if trimmed_line == "class INDEP {" {
                context["group_side"] = "INDEP";
                context["expect_faction"] = true;
            } else if trimmed_line == "class EAST {" {
                context["group_side"] = "OPFOR";
                context["expect_faction"] = true;
            } else if trimmed_line == "class WEST {" {
                context["group_side"] = "BLUFOR";
                context["expect_faction"] = true;
            } else if trimmed_line == "class CIV {" {
                context["group_side"] = "CIV";
                context["expect_faction"] = true;
            } else if "expect_faction" in context && context["expect_faction"] && trimmed_line.starts_with("class ") {
                // The faction class groups are nested in, their faction is this class
                context["group_faction"] = faction_class_name(trimmed_line);
                context["expect_faction"] = false;
            }
            replacement += processed_line + "\n";
        }
        index += 1;
    }
    
    return replacement;
}

const PACKS = load_json("packs");
const VEHICLES = load_vehicles();

let addons = HEMTT_VFS.join("addons").list();
for addon in addons {
    if !addon.is_dir() {
        continue;
    }
    let files = get_config(addon);
    for file in files {
        let content = file.open_file().read();
        let lines = content.split("\n");
        
        // Check if file needs processing
        let touched = false;
        for line in lines {
            line.trim();
            if line.starts_with("@") {
                touched = true;
                break;
            }
        }
        
        if touched {
            debug("Processing file: " + file);
            let replacement = process_lines(lines, 0, #{});
            debug("Writing modified file: " + file);
            file.create_file().write(replacement);
            // if addon.file_name() == "civilians" {
            //     HEMTT_RFS.join("debug").join(file.file_name()).create_file().write(replacement);
            // }
        }
    }
}
