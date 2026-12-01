// Personal experimental Remastered 5.01 override; independent of Wisp/TTS.
// Ask for the existing Jump transition, preserving its normal eligibility tests.
@wrapMethod(CExplorationStateCombat)
function StateChangePrecheck() : name
{
    if (thePlayer && thePlayer.IsAlive()
        && thePlayer.GetBIsInputAllowed()
        && thePlayer.GetBIsCombatActionAllowed()
        && !thePlayer.IsInCombatAction()
        && !theGame.GetGuiManager().IsAnyMenu()
        && !theGame.IsDialogOrCutscenePlaying()
        && !theGame.IsCurrentlyPlayingNonGameplayScene()
        && m_ExplorationO.IsOnGround()
        && m_ExplorationO.m_InputO.IsJumpJustPressed()
        && m_ExplorationO.StateWantsAndCanEnter('Jump'))
    {
        // Same state exit used by the game's combat -> fall/slide transitions.
        CancelToExploration();
        return 'Jump';
    }
    return wrappedMethod();
}
