// ============================================================================
// HoH_ZedInfo
//  - Maneja la lista de Zeds que pueden ser usados por las oleadas
//  - Carga HoH_Zeds.ini
// ============================================================================

class HoH_ZedInfo extends Object config(HoH_Zeds); // PAQUETE: HoH_Stuff

struct SZed
{
    var() config string Alias;      // Clave/código corto para usar en squads/oleadas
    var() config string ZedClass;   // Ruta completa del zed ("Paquete.ZombieXXX")
    var() config float  Pct;        // Chance relativo de este zed; 1.0 = siempre, <1 = chance, 0/auto = igualitario
};

var config array<SZed> Zeds;

/**
 * Busca un zed por alias (devuelve índice, o -1 si no está).
 */
function int FindZedByAlias(string ZedAlias)
{
    local int i;
    for (i=0; i<Zeds.Length; ++i)
        if (Zeds[i].Alias ~= ZedAlias)
            return i;
    return -1;
}

/**
 * Devuelve la clase de zed registrado, usando el alias (o string vacío si no está).
 */
function string GetZedClass(string ZedAlias)
{
    local int idx;
    idx = FindZedByAlias(ZedAlias);
    if (idx >= 0)
        return Zeds[idx].ZedClass;
    return "";
}

/**
 * Carga zeds desde ini automáticamente (opcional, sólo si quieres forzar reload dinámico).
 * Sino con “defaultproperties” y “ini” ya se cargan al instanciar el objeto.
 */
function LoadZeds()
{
    // En UnrealScript las propiedades "config" ya se rellenan del .ini en el spawn del objeto;
    // si necesitas forzar reload, usa esto:
    StaticSaveConfig();
}

/**
 * Ejemplo de validación simple tras cargar (para debug o reportar errores de config)
 */
function ValidateZeds()
{
    local int i;
    for(i = 0; i < Zeds.Length; ++i)
    {
        if(Zeds[i].Alias == "" || Zeds[i].ZedClass == "")
            Log("[HoH_ZedInfo] WARNING: Zed mal definido en idx "$i$": Alias="$Zeds[i].Alias$" Clase="$Zeds[i].ZedClass);
    }
}