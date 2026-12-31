printl( "COOP" );
//Enables Scripted Mode: Scope and VScript Hooks and Callbacks
//CONSIDER STRIPPER RUNS AFTER VSCRIPT
//IncludeScript ("blendermode.nut");
//IncludeScript ("config.nut");
IncludeScript("vslib");
getroottable()["WHITE"]		<- "\x01"
getroottable()["BLUE"]		<- "\x03"
getroottable()["ORANGE"]	<- "\x04"
getroottable()["GREEN"]		<- "\x05"
IncludeScript ("debug.nut");
//sm_vs_exec debug_directoroptions

::initializeBeforeAllFrameworkGlobalVariables <- function()
{
	::nowexecScriptName <- ""
	::nowLocalScriptExec <- 0
	::nowinScriptfromaMap <- false;
	::nowWanderingPermit <- true;
	//Teleport the one ahead (opt-in; default off)
	::nowflTeleportRusher <- false;
	//Teleport the one behind (opt-in; default off)
	::nowflTeleportSlacker <- false;
	//Slows the one ahead
	::nowflSpeedAhead <- true;
	//Speeds the one behind
	::nowflSpeedBehind <- true;
	//Teleport Tanks to the one Ahead
	::nowflTankAhead <- true;
	// Anti-Rush 1.26 options. Distances keep this mod's 1810/990 (upstream uses 3000).
	::nowAntiRushPlayers <- 3;
	::nowAntiRushFinale <- 0; // 0=off when finale starts (current port), 1=all finales, 2=gauntlet only
	::nowAntiRushIncapped <- 0;
	::nowAntiRushHealth <- 0;
	::nowAntiRushHealth2 <- 0;
	::nowAntiRushFlash <- 0; // 0=off. Upstream default is 1, kept off here with health drain.
	::nowAntiRushSound <- ""; // empty=off. Upstream default is player/neck_snap_01.wav
	::nowAntiRushWarnTime <- 15.0;
	::nowAntiRushTime <- 10;
	::nowAntiRushTanks <- 1; // 0=disable anti-rush while Tanks are alive
	// false = default de Anti-Rush 1.26: el anti-rush sigue activo con Tanks vivos.
	// true = desactiva el anti-rush mientras haya cualquier Tank vivo.
	::nowAntiRushDisableWithTank <- false;
	// Estados especiales: incapacitado, curando, reanimando, cargado/golpeado por Charger, o en ascensor.
	// 0 = teletransporte normal: ignora esos estados y teletransporta como siempre.
	// 1 = bloquear teletransportes mientras cualquier superviviente este en uno de esos estados (por defecto; coincide con las exclusiones del upstream).
	// 2 = teletransportar a todos junto al superviviente que esta en ese estado. Respeta nowflTeleportRusher/nowflTeleportSlacker; si ambos estan apagados, el modo 2 no hace nada.
	::nowAntiRushStateMode <- 1;
	::nowAntiRushRangeLead <- 1810.0;
	::nowAntiRushRangeLast <- 990.0;
	::nowAntiRushHintWarn <- {};
	::nowAntiRushHintLast <- {};
	::nowAntiRushTeleportLast <- {};
	::survivorlist <-[];
	::speedlist <-[];
	::flowlist <-[];
	::countflow<- 0;
	
	::timerIndex1<- 0;
	::timerIndex2<- 0;
	::timerIndex3<- 0;
}

if ( (developer() > 0) || (DEBUG == 1))
{
	ClientPrint(null, 3, BLUE+"Scripted Mode");
}
initializeBeforeAllFrameworkGlobalVariables();