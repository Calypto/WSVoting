class MutWSVoting extends Mutator;

var WSVotingConfig Config;
var config bool bEnabled;

function PostBeginPlay()
{
    super.PostBeginPlay();

    foreach AllObjects(class'WSVotingConfig', Config)
        break;

    if(Config == None)
    {
        Config = new(None, "WSVoting") class'WSVotingConfig';
        Config.SaveConfig();
    }
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
    local WSMapClient MC;

    if(bEnabled)
    {
        if(PlayerController(Other) != None)
        {
            MC = spawn(class'WSMapClient', Other);
            if(MC != None)
                MC.MutatorOwner = self;
        }
        else if(VotingReplicationInfoBase(Other) != None)
        {
            // Stock VRI sets bOnlyRelevantToOwner but inherits bAlwaysRelevant=True from
            // ReplicationInfo, which overrides it, so every player's VRI went to every client.
            Other.bAlwaysRelevant = false;
        }
    }

    return true;
}

function NotifyLogout(Controller Exiting)
{
    local WSMapClient MC;

    // WSMapClients aren't destroyed with their owner; remove the leaver's and any orphans.
    if(PlayerController(Exiting) != None)
        foreach DynamicActors(class'WSMapClient', MC)
            if(MC.Owner == Exiting || MC.Owner == None || MC.Owner.bDeleteMe)
                MC.Destroy();

    super.NotifyLogout(Exiting);
}

simulated function Tick(float DeltaTime)
{
    local PlayerController LocalPC;

    if (Level.NetMode == NM_DedicatedServer)
    {
        Disable('Tick');
        return;
    }

    if (LocalPC == None)
        LocalPC = Level.GetLocalPlayerController();

    if ( (LocalPC != None) && (LocalPC.Player != None) && (LocalPC.Player.InteractionMaster != None) )
    {
        LocalPC.Player.InteractionMaster.AddInteraction(string(Class'WSVotingInteraction'), LocalPC.Player);
        Disable('Tick');
    }
}

static function FillPlayInfo (PlayInfo PlayInfo)
{
    local byte weight;

	PlayInfo.AddClass(Default.Class);
    PlayInfo.AddSetting("WSVoting", "bEnabled", "Enable WSVoting", 0, weight++, "Check");
    PlayInfo.PopClass();

    super.FillPlayInfo(PlayInfo);
}

static event string GetDescriptionText(string PropName)
{
	switch (PropName)
	{
		case "bEnabled": return "Check this to enable WSVoting";
    }

	return Super.GetDescriptionText(PropName);
}


defaultproperties
{
    bAddToServerPackages=true
    FriendlyName="WS Voting V10"
    Description="WS Voting V10"
    RemoteRole=ROLE_SimulatedProxy
    bAlwaysRelevant=true
    bEnabled=true
}