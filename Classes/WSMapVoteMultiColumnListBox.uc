//this class is only needed to fix a bug, DefaultListClass was ignored and hardcoded
class WSMapVoteMultiColumnListBox extends MapVoteMultiColumnListBox;

function LoadList(VotingReplicationInfo LoadVRI)
{
	local int i,g;
    local class<MapVoteMultiColumnList> mapVoteClass;

	ListArray.Length = LoadVRI.GameConfig.Length;
	for( i=0; i<LoadVRI.GameConfig.Length; i++)
	{
        //wtf why was this hardcoded
		//ListArray[i] = new class'MapVoteMultiColumnList';

		mapVoteClass = class<MapVoteMultiColumnList>(DynamicLoadObject(DefaultListClass, class'Class'));
		ListArray[i] = new mapVoteClass;
		ListArray[i].LoadList(LoadVRI,i);
		if( LoadVRI.GameConfig[i].GameClass ~= PlayerOwner().GameReplicationInfo.GameClass )
			g = i;
	}
	ChangeGameType(g);
}

// Stock InitBaseList returns early when handed the current List, which is always the case for the
// call from InitComponent, so MyList stays None until LoadList swaps in a real list. If the page opens
// before the map list has replicated, LoadList never runs and every frame logs
// "PreDraw() has invalid components" plus Accessed None 'MyList' in AlignBK.
function InitBaseList(GUIListBase LocalList)
{
	super.InitBaseList(LocalList);

	if (MyList == None && LocalList != None && LocalList == List)
		super(GUIListBoxBase).InitBaseList(LocalList);
}

defaultproperties
{
}