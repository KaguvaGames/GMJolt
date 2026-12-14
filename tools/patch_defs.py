"""After extgen: functions that take a definition also take a plain struct, { shape: box, z: 5 }. tools/mac/extgen.sh calls it."""
import pathlib, re
path = pathlib.Path(__file__).resolve().parents[1] / 'source/GMJolt_gml/scripts/GMJolt_API/GMJolt_API.gml'
text = path.read_text(encoding='utf-8')
text, n = re.subn(r'    if \((_\w+)\.__uid != \d+\) show_error\(\$"\{_GMFUNCTION_\} :: _\w+ expected (Jolt\w+Def)", true\);\n',
                  r'    if (!is_instanceof(\1, \2)) \1 = __jolt_def(\1, new \2(), _GMFUNCTION_);\n', text)
if n:
    text += '''
/// Copies a plain struct into a definition. A name that is not one of its fields is an error: it is a typing mistake
/// @ignore
function __jolt_def(_from, _def, _where)
{
    if (!is_struct(_from)) show_error($"{_where} :: expected a struct", true);
    var _names = struct_get_names(_from);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        if (!struct_exists(_def, _names[_i])) show_error($"{_where} :: there is no field {_names[_i]}", true);
        _def[$ _names[_i]] = _from[$ _names[_i]];
    }
    return _def;
}
'''
    path.write_text(text, encoding='utf-8', newline='\n')
print(f'definitions from plain structs: {n} functions')
