// ============================================================================
// HoH_GameLength     - ARREGLADO: CARGA CORRECTA DE SANDBOX EN HoH_Game.ini
// ============================================================================

class HoH_GameLength extends Object config(HoH_Game);

// --- Estructura del game config ---
struct SGameDef
{
    var() config string Name;
    var() config array<string> Waves;
    var() config array<string> Zeds;
    var() config string Author;
    var() config string GameTitle;
    var() config int MinDifficulty, MaxDifficulty;
    var() config int StartingCashBonus;
};

var config array<SGameDef> Games;
var config string ActivePreset; // <--- Conservar nombre/nombre buscado
var HoH_WaveInfo WaveInfo;
var HoH_ZedInfo  ZedInfo;
var int ActiveGameIdx;


// --- Busca la partida por sección (NOMBRE) del INI ---
function int FindGameByName(string GameName)
{
    local int i;
    for(i=0; i<Games.Length; ++i)
        if (Games[i].Name ~= GameName || Caps(Games[i].GameTitle) ~= Caps(GameName))
            return i;
    return -1;
}

function LoadGame(string PresetName)
{
    local int i;
    
    if (Zeds.Length > 0)
    {
        ZedInfo = new(None, Zeds[0]) class'HoH_ZedInfo';
    }
    
    WaveInfo = new(None, Waves[0]) class'HoH_WaveInfo';
}

function ValidateGameConfig()
{
    local int i, j;
    local string key;
    for(i=0; i<Games[ActiveGameIdx].Waves.Length; ++i)
    {
        key = Games[ActiveGameIdx].Waves[i];
        if(WaveInfo.FindWaveByName(key) == -1)
            Log("[HoH_GameLength] WARNING: Wave '"$key$"' no existe.");
    }
    for(j=0; j<Games[ActiveGameIdx].Zeds.Length; ++j)
    {
        key = Games[ActiveGameIdx].Zeds[j];
        if(ZedInfo.FindZedByAlias(key) == -1)
            Log("[HoH_GameLength] WARNING: Zed '"$key$"' no existe.");
    }
}

defaultproperties
{}