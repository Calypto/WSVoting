// this runs on server and client so that when client selects a map,
// server response with texture name.
// Only relevant to its owning player (one channel per client, not one per player).
class WSMapClient extends Actor;

var string CurrentMapTexture, CurrentVoteMapTexture;
var MutWSVoting MutatorOwner; // set by MutWSVoting when spawned (server only)

replication
{
    reliable if(Role == ROLE_Authority)
        ClientSetTexture;

    reliable if(Role < ROLE_Authority)
        ServerSelectMap, ServerVoteMap;
}

function string FindMapTexture(string mapName)
{
    local WSVotingConfig Config;
    local int i;

    if(MutatorOwner == None)
        return "";

    Config = MutatorOwner.Config;
    if(Config == None)
        return "";

    // backwards so the last matching entry wins (same as the old forward scan), but stop at the first hit
    for(i=Config.Maps.Length-1;i>=0;i--)
        if(Config.Maps[i].MapName ~= mapName)
            return Config.Maps[i].Texture;

    return Config.DefaultTexturePackage$"."$mapName;
}

function ServerSelectMap(int index, string mapName)
{
    local string Tex;

    Tex = FindMapTexture(mapName);
    if(Tex != "")
        ClientSetTexture(Tex, false); // runs locally for a listen-server host

}

function ServerVoteMap(int index, string mapName)
{
    local string Tex;

    Tex = FindMapTexture(mapName);
    if(Tex != "")
        ClientSetTexture(Tex, true);

}

simulated function ClientSetTexture(string Tex, bool bVote)
{
    if(bVote)
        CurrentVoteMapTexture = Tex;
    else
        CurrentMapTexture = Tex;
}

defaultproperties
{
    bHidden=true
    DrawType=DT_None
    RemoteRole=ROLE_SimulatedProxy
    bUpdateSimulatedPosition=false
    bAlwaysRelevant=false
    bOnlyRelevantToOwner=true
    NetUpdateFrequency=1
}
