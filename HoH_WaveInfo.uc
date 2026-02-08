// ============================================================================
// HoH_WaveInfo
//  - Maneja la lista de oleadas ("waves") usadas en las partidas
//  - Carga HoH_Waves.ini y define squads de zeds para cada wave
// ============================================================================

class HoH_WaveInfo extends Object config(HoH_Waves); // PAQUETE: HoH_Stuff

struct SWave
{
    var() config string Name;          // Nombre/clave de la oleada
    var() config array<string> Squads; // Lista de squads (EJ: "8*Clot", "2*Scrake")
    var() config int Counter;          // Cantidad base de zeds/spawns en la wave
    var() config bool bOpenTrader;     // Si hay trader/tienda abierta antes de wave (false = shop cerrado)
    var() config float TraderTime;     // Seconds de trader/preparatorio antes de wave
    var() config string Title;         // Título/literal mostrado en UI
    var() config string Message;       // Mensaje de inicio para UI
    // Puedes añadir más campos según tus necesidades
};

var config array<SWave> Waves;

/**
 * Busca una wave por nombre (devuelve índice, o -1 si no está).
 */
function int FindWaveByName(string WaveName)
{
    local int i;
    for (i=0; i<Waves.Length; ++i)
        if (Waves[i].Name ~= WaveName)
            return i;
    return -1;
}

/**
 * Devuelve el struct de wave por nombre; si no existe, return null.
 */
function SWave GetWave(string WaveName)
{
    local int idx;
    local SWave emptyWave;
    idx = FindWaveByName(WaveName);
    if (idx >= 0)
        return Waves[idx];
    return emptyWave; // Esta línea es válida y compila sin error ni warning.
}

/**
 * Devuelve la lista de squads de una wave por nombre.
 */
function array<string> GetSquads(string WaveName)
{
    local int idx;
    local array<string> emptySquads; // Inicializado vacío por defecto
    idx = FindWaveByName(WaveName);
    if (idx >= 0)
        return Waves[idx].Squads;
    return emptySquads; // Devuelve el array vacío correctamente
}

/**
 * Valida la estructura de las oleadas para evitar errores críticos de config.
 * Detecta waves sin squads, sin nombre, etc.
 */
function ValidateWaves()
{
    local int i, j;
    for(i=0; i<Waves.Length; ++i)
    {
        if(Waves[i].Name == "")
            Log("[HoH_WaveInfo] WARNING: Wave sin nombre en idx "$i);
        if(Waves[i].Squads.Length == 0)
            Log("[HoH_WaveInfo] WARNING: Wave "$Waves[i].Name$" no tiene squads definidos.");
        // Lógica extra si quieres analizar syntax de squads, (por ejemplo, validar alias de zeds)
        for(j=0; j<Waves[i].Squads.Length; ++j)
        {
            if(Waves[i].Squads[j] == "")
                Log("[HoH_WaveInfo] WARNING: Squad vacío en wave "$Waves[i].Name$" idx "$j);
        }
    }
}

/**
 * Carga/relee waves desde ini (generalmente no requerido salvo reload dinámico)
 */
function LoadWaves()
{
    StaticSaveConfig();
    ValidateWaves();
}