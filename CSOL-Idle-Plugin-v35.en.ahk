#Requires AutoHotkey v2.0
#SingleInstance Ignore
h := 0
owner := 0
state := [false,false]
panel := Gui(, "CSOL Idle Plugin · v35")
panel.MarginY := 3
panel.SetFont("s10","Segoe UI")
statusLine := panel.AddEdit("xm w380 h23 ReadOnly -Tabstop -E0x200","In the game, press Ctrl+Alt+F7 to bind")
hudDump := false
hudSource := ""
killHits := killEpoch := killAnchor := 0
killReading := killLocked := false
killLast := -1
killBox := panel.AddCheckbox("xm w380 Checked","Stop at 5,000 kills · Sample every 5 min")
sampleDue := 0
sampleValue := ""
killText := panel.AddText("xm w182 h24 Border Center +0x200","Live · Waiting")
sampleText := panel.AddText("x+4 yp w194 h24 Border Center +0x200","5 min · Waiting")
killBox.OnEvent("Click",ResetKills)
circleRun := false
circleBtn := panel.AddButton("xm w380 h33","Wide circle + primary   Ctrl+Alt+F2")
circleBtn.OnEvent("Click",RunSwitch)
circleLabel := panel.AddText("xm w380","Turn 15% · Lower for wider circles")
circleRate := panel.AddSlider("xm w380 h23 Range5-100",15)
circleRate.OnEvent("Change", (*) => circleLabel.Text := "Turn " circleRate.Value "% · Lower for wider circles")
leftMode := false
downHeld := false
downBtn := panel.AddButton("xm w260 h31","Look down + alt fire   Ctrl+Alt+B")
downBtn.OnEvent("Click",DownFire)
lookKey := panel.AddDropDownList("x+5 w115 Choose1",["PageDown","L","V","N"])
shuffleOn := false
extraMove := panel.AddCheckbox("xm w380 Checked","Extra moves · Peek, retreat and pause")
fiveKeys := mousePosts := 0
fiveBox := panel.AddCheckbox("xm w380 Checked","Mouse move every 5 key-downs")
fiveBox.OnEvent("Click",ResetFive)
visitDue := testUntil := 0
visiting := false
visitBox := panel.AddCheckbox("xm w260 Checked","Focus every 5 min · Fire for 5 s")
visitCount := 0
visitLabel := panel.AddText("x+2 yp w118 Right","Visits 0")
visitBox.OnEvent("Click",ResetVisit)
InstallKeybdHook()
InstallMouseHook()
SetTimer(CheckVisit,500)
soloOn := false
styleId := 0
mixBtn := panel.AddButton("xm w380 h32","Shuffle movement   Ctrl+Alt+M")
mixBtn.OnEvent("Click",MixSwitch)
panel.AddButton("xm w186 h32","Mix + left   Ctrl+Alt+G").OnEvent("Click",MixFire.Bind(true))
panel.AddButton("x+6 w188 h32","Mix + right   Ctrl+Alt+H").OnEvent("Click",MixFire.Bind(false))
keyMode := panel.AddCheckbox("xm w380 Checked","Keyboard fire · J primary, K secondary")
keyMode.OnEvent("Click", (*) => RefreshUI())
leftBtn := panel.AddButton("xm w360 h36")
leftBtn.OnEvent("Click", SelectAttack.Bind(true))
buttons := [panel.AddButton("w360 h36"),panel.AddButton("w360 h36")]
holdMode := panel.AddCheckbox("xm w360","Repeat right button every 200 ms")
holdMode.OnEvent("Click", SyncHold)
buttons[1].OnEvent("Click", SelectAttack.Bind(false))
buttons[2].OnEvent("Click", ToggleAction.Bind(2))
turnDown := false
speedLabel := panel.AddText("w360","Right turn · 30% key hold")
rate := panel.AddSlider("w360 Range10-100",30)
rate.OnEvent("Change", SpeedChanged)
phase := 0
finishStep := false
stepMs := 80
walkBtn := panel.AddButton("xm w360 h38","Step, return and turn   Ctrl+Alt+F11")
walkBtn.OnEvent("Click", WalkSwitch)
sideMode := false
leadD := false
orbit := false
orbitBtn := panel.AddButton("xm w360 h34","WASD loop   Ctrl+Alt+F4")
orbitBtn.OnEvent("Click",OrbitSwitch)
jumpMode := false
airHeld := [false,false]
jumpBtn := panel.AddButton("xm w360 h34","A/D jump + crouch   Ctrl+Alt+F3")
jumpBtn.OnEvent("Click", JumpSwitch)
adBtn := panel.AddButton("xm w360 h36","A/D strafe   Ctrl+Alt+F6")
adBtn.OnEvent("Click", SideSwitch)
panel.AddText("xm w360","Step length in ms (1–9999)")
stepBox := panel.AddComboBox("xm w360 Choose2",["50","80","110","140","170","200","500","1000","2000","5000","9999"])
busyR := rHeld := false
autoR := panel.AddCheckbox("xm w360","Auto-reload while firing")
autoR.OnEvent("Click",PlanR)
panel.AddText("xm w360","Fire interval (s)                 Reload wait (s)")
gapR := panel.AddDropDownList("xm w175 Choose4",["2","3","5","8","10","15","20","30","45","60"])
waitR := panel.AddDropDownList("x+10 w175 Choose4",["1","1.5","2","3","4","5","6","8","10"])
gapR.OnEvent("Change",PlanR)
oneR := panel.AddButton("xm w360 h32","Reload now   Ctrl+Alt+R")
oneR.OnEvent("Click",ReloadOnce)
deadline := 0
panel.AddText("xm w360","Stop after 1–1440 minutes")
durationBox := panel.AddComboBox("xm w360 Choose1",["30","60","120"])
clockLabel := panel.AddText("xm w360 Center","No timer set")
panel.AddButton("xm w175 h32","Start / Reset timer").OnEvent("Click",StartClock)
panel.AddButton("x+10 w175 h32","Cancel timer").OnEvent("Click",CancelClock)
panel.AddButton("xm w360 h40","Stop all   Ctrl+Alt+F10").OnEvent("Click", StopAll)
panel.OnEvent("Close", (*) => ExitApp())
OnExit(StopAll)
RefreshUI()
SetTimer(WatchGame, 300)
SetTimer(KillTick,1000)
panel.Show()
^!b::{
    DownFire()
    KeyWait("b")
}
^!g::{
    MixFire(true)
    KeyWait("g")
}
^!h::{
    MixFire(false)
    KeyWait("h")
}
^!m::{
    MixSwitch()
    KeyWait("m")
}
^!F7::{
    global h,owner,panel
    if visiting
        return
    w := WinExist("A")
    if !w || w = panel.Hwnd {
        PanelStatus("Switch to the game first.")
        return
    }
    try {
        pid := WinGetPID(w)
    } catch {
        PanelStatus("Window closed. Try again.")
        return
    }
    exe := "Unknown process"
    try exe := WinGetProcessName(w)
    caption := "(untitled)"
    try caption := WinGetTitle(w)
    KeyWait("F7")
    question := "Bind this game window?`n`nTitle: " caption "`nProcess: " exe "`nPID: " pid
    if MsgBox(question,"Confirm game window","YesNo Default2 Icon? 262144") != "Yes" {
        PanelStatus("Canceled. Previous binding kept.")
        return
    }
    Critical()
    if !WinExist("ahk_id " w " ahk_pid " pid) {
        PanelStatus("Window closed. Bind again.")
        return
    }
    StopAll()
    if state[1] || state[2] || phase || circleRun || downHeld || rHeld || airHeld[1] || airHeld[2]
        return
    owner := pid
    h := w
    SetVisitCount(0)
    ResetKills()
    panel.Title := "Bound to " exe "  PID " pid
    PanelStatus("Bound to " exe " · Ctrl+Alt+F10 stops all")
}
^!F1::{
    ResetForward()
    KeyWait("F1")
}
^!F2::{
    RunSwitch()
    KeyWait("F2")
}
^!F3::{
    JumpSwitch()
    KeyWait("F3")
}
^!F4::OrbitSwitch()
^!F5::{
    SelectAttack(true)
    KeyWait("F5")
}
^!F8::{
    SelectAttack(false)
    KeyWait("F8")
}
^!F9::ToggleAction(2)
^!F10::StopAll()
^!F11::WalkSwitch()
^!F6::SideSwitch()
^!r::ReloadOnce()
ValidGame() {
    global h,owner
    try
        return h && WinGetPID(h) = owner
    return false
}
SelectAttack(useLeft,*) {
    global leftMode,state
    Critical()
    if circleRun {
        StopActions(true)
        return
    }
    if state[1] {
        same := leftMode = useLeft
        ToggleAction(1)
        if same || state[1]
            return
    }
    leftMode := useLeft
    ToggleAction(1)
}
RefreshUI() {
    global buttons,state,leftBtn,leftMode,keyMode,holdMode
    keyMode.Enabled := !state[1]
    holdMode.Enabled := !keyMode.Value
    leftBtn.Text := "Hold left / J    " (state[1] && leftMode = 1 ? "On" : "Off") "   Ctrl+Alt+F5"
    buttons[1].Text := "Hold right / K    " (state[1] && !leftMode ? "On" : "Off") "   Ctrl+Alt+F8"
    buttons[2].Text := "Turn right    " (state[2] ? "On" : "Off") "   Ctrl+Alt+F9"
}
SendAction(i,on) {
    static clickPoint := 0
    global h,leftMode
    if i = 1 {
        if keyMode.Value {
            vk := leftMode ? 0x4A : 0x4B
            scan := leftMode ? 0x240001 : 0x250001
            KeyPost(on ? 0x100 : 0x101,vk,on ? scan : (scan | 0xC0000000))
            return
        }
        msg := leftMode ? (on ? 0x201 : 0x202) : (on ? 0x204 : 0x205)
        target := "ahk_id " h " ahk_pid " owner
        if on {
            WinGetClientPos(,,&cw,&ch,target)
            if cw < 2 || ch < 2
                throw Error("Invalid game client area")
            clickPoint := ((ch//2) << 16) | (cw//2)
        }
        PostMessage(msg,on ? (leftMode ? 1 : 2) : 0,clickPoint,,target)
    }
    else
        KeyPost(on ? 0x100 : 0x101,0x27,on ? 0x014D0001 : 0xC14D0001)
}
SpeedChanged(*) {
    global rate,speedLabel
    speedLabel.Text := "Right turn · " rate.Value "% key hold"
}
^!Up::AdjustRate(10)
^!Down::AdjustRate(-10)
AdjustRate(delta) {
    global rate
    rate.Value := Max(10,Min(100,rate.Value+delta))
    SpeedChanged()
}
WatchGame() {
    global h,owner,panel,state,turnDown
    Critical()
    if !h || ValidGame()
        return
    SetTimer(RepeatHold,0)
    SetTimer(Pulse,0)
    h := owner := 0
    ResetKills()
    ResetFive()
    ResetVisit()
    SoloClear()
    PanelStatus("Window closed. Binding cleared.")
    EndDown()
    EndRun()
    CancelR()
    WalkEnd()
    CancelClock()
    turnDown := state[1] := state[2] := false
    panel.Title := "Game closed · Unbound"
    RefreshUI()
}
Pulse() {
    global state,turnDown,rate
    Critical()
    if !ValidGame() {
        WatchGame()
        return
    }
    if !state[2]
        return
    pct := circleRun ? circleRate.Value : rate.Value
    want := !turnDown || pct = 100
    if want != turnDown {
        try SendAction(2,want)
        catch {
            StopAll()
            PanelStatus("Check the game. Use Stop all if needed.","Turn failed")
            return
        }
        turnDown := want
    }
    period := circleRun ? (pct < 12 ? 320 : 140) : 200
    SetTimer(Pulse,-Max(1,Round(period*(want ? pct : 100-pct)/100)))
}
ToggleAction(i,*) {
    global state,turnDown
    Critical()
    if downHeld && !EndDown()
        return
    if circleRun {
        StopActions(true)
        return
    }
    if !ValidGame() {
        WatchGame()
        PanelStatus("Press Ctrl+Alt+F7 in the game.","Unbound")
        return
    }
    if i = 2 && phase {
        WalkSwitch()
        return
    }
    try {
        if i = 1 {
            SetTimer(RepeatHold,0)
            if busyR
                CancelR()
            if rHeld
                return
            SendAction(1,!state[1])
            state[1] := !state[1]
            SyncHold()
            PlanR()
        } else if state[2] {
            if turnDown
                SendAction(2,false)
            SetTimer(Pulse,0)
            turnDown := state[2] := false
        } else {
            state[2] := true
            Pulse()
        }
        RefreshUI()
    } catch {
        PanelStatus("Check the window and retry Stop all.","Send failed")
    }
}
StopAll(*) {
    SoloClear()
    StopActions(false)
    ResetFive()
    ResetVisit()
}
StopActions(keepClock) {
    global state,turnDown
    Critical()
    EndDown()
    CancelR()
    WalkEnd()
    EndRun()
    if !keepClock
        CancelClock()
    SetTimer(RepeatHold,0)
    SetTimer(Pulse,0)
    for i,active in state {
        if active && ValidGame() && (i = 1 || turnDown) {
            try SendAction(i,false)
            catch {
                PanelStatus("Press Ctrl+Alt+F10 again.","Release failed")
                continue
            }
        }
        state[i] := false
    }
    if !state[2]
        turnDown := false
    RefreshUI()
}
StartClock(*) {
    global deadline,durationBox
    Critical()
    if !ValidGame() {
        PanelStatus("Bind with Ctrl+Alt+F7 first.","Timer inactive")
        return
    }
    mins := Trim(durationBox.Text)
    if !RegExMatch(mins,"^[0-9]{1,4}$") || mins < 1 || mins > 1440 {
        PanelStatus("Enter 1–1440 whole minutes.")
        return
    }
    deadline := DllCall("GetTickCount64","UInt64") + mins*60000
    SetTimer(UpdateClock,250)
    UpdateClock()
}
CancelClock(*) {
    global deadline,clockLabel
    SetTimer(UpdateClock,0)
    deadline := 0
    clockLabel.Text := "No timer set"
}
UpdateClock() {
    global deadline,clockLabel,state
    Critical()
    if !deadline
        return
    left := Ceil((deadline-DllCall("GetTickCount64","UInt64"))/1000)
    if left > 0 {
        clockLabel.Text := Format("Remaining  {:02}:{:02}:{:02}",left//3600,Mod(left//60,60),Mod(left,60))
        return
    }
    if phase >= 1 && (orbit || phase <= 4) {
        WalkSwitch()
        clockLabel.Text := "Finishing cycle"
        return
    }
    StopAll()
    clockLabel.Text := (state[1] || state[2] || phase || circleRun || downHeld || rHeld || airHeld[1] || airHeld[2]) ? "Release failed. Press Ctrl+Alt+F10." : "Time up. Stop requested."
}
SyncHold(*) {
    global state,holdMode
    Critical()
    SetTimer(RepeatHold, (!keyMode.Value && !leftMode && !busyR && state[1] && holdMode.Value && ValidGame()) ? 200 : 0)
}
RepeatHold() {
    global state,holdMode
    Critical()
    if keyMode.Value || leftMode || busyR || !state[1] || !holdMode.Value || !ValidGame() {
        SetTimer(RepeatHold,0)
        WatchGame()
        return
    }
    try SendAction(1,true)
    catch {
        SetTimer(RepeatHold,0)
        holdMode.Value := 0
        PanelStatus("Repeat paused. Press Ctrl+Alt+F10.","Send failed")
    }
}
OrbitSwitch(*) {
    StartMotion(false,true)
}
SideSwitch(*) {
    StartMotion(true)
}
WalkSwitch(*) {
    StartMotion(false)
}
StartMotion(side,circle := false,jump := false,mix := false) {
    global shuffleOn
    global jumpMode,jumpBtn
    global orbit,orbitBtn
    global sideMode,leadD,adBtn
    global phase,finishStep,walkBtn,state
    Critical()
    if downHeld {
        StopActions(true)
        if downHeld || state[1]
            return
    }
    if circleRun {
        StopActions(true)
        return
    }
    if phase {
        if orbit || phase <= 4 {
            finishStep := true
            activeBtn := shuffleOn ? mixBtn : jumpMode ? jumpBtn : orbit ? orbitBtn : (sideMode ? adBtn : walkBtn)
            activeBtn.Text := "Finishing cycle"
        } else
            WalkEnd()
        return
    }
    if !ValidGame() {
        PanelStatus("Bind the game first.")
        return
    }
    if state[2]
        ToggleAction(2)
    if !state[2] && ValidGame() {
        PanelStatus("Bound · Ctrl+Alt+F10 stops all")
        shuffleOn := mix
        jumpMode := jump
        orbit := circle
        sideMode := side
        leadD := false
        WalkTick()
    }
}
WalkKey(p,down) {
    global h
    if orbit {
        idx := (p+1)//2
        vk := [0x57,0x44,0x53,0x41][idx]
        scan := [0x110001,0x200001,0x1F0001,0x1E0001][idx]
        KeyPost(down ? 0x100 : 0x101,vk,down ? scan : (scan | 0xC0000000))
        return
    }
    if p = 5 {
        SendAction(2,down)
        return
    }
    if sideMode && styleId != 5 {
        useD := (p = 1) = leadD
        vk := useD ? 0x44 : 0x41
        scan := useD ? 0x200001 : 0x1E0001
    } else {
        vk := p = 1 ? 0x57 : 0x53
        scan := p = 1 ? 0x110001 : 0x1F0001
    }
    KeyPost(down ? 0x100 : 0x101,vk,down ? scan : (scan | 0xC0000000))
}
WalkEnd() {
    global shuffleOn,mixBtn,styleId
    shuffleOn := false
    mixBtn.Text := "Shuffle movement   Ctrl+Alt+M"
    global jumpMode,jumpBtn
    global orbit,orbitBtn
    global phase,finishStep,walkBtn
    global sideMode,adBtn
    Critical()
    SetTimer(WalkTick,0)
    ReleaseAir()
    jumpMode := false
    jumpBtn.Text := "A/D jump + crouch   Ctrl+Alt+F3"
    if ValidGame() && Mod(phase,2) {
        try WalkKey(phase,false)
        catch {
            walkBtn.Text := "Release failed. Press Ctrl+Alt+F10."
            return
        }
    }
    styleId := 0
    orbit := false
    orbitBtn.Text := "WASD loop   Ctrl+Alt+F4"
    sideMode := false
    adBtn.Text := "A/D strafe   Ctrl+Alt+F6"
    phase := 0
    finishStep := false
    walkBtn.Text := "Step, return and turn   Ctrl+Alt+F11"
}
WalkTick() {
    global phase,finishStep,stepMs,stepBox,rate,walkBtn,deadline,leadD,sideMode,adBtn
    static times := [], plans := [[150,190,350,"Side peek"],[240,420,450,"Advance and retreat"],[180,950,650,"Pause and observe"]]
    Critical()
    if !ValidGame() {
        WatchGame()
        return
    }
    try {
        if Mod(phase,2)
            WalkKey(phase,false)
        if phase = (orbit ? 8 : 4) && finishStep {
            WalkEnd()
            return
        }
        if shuffleOn && (phase = 0 || phase = (orbit ? 8 : 4)) {
            phase := 0
            NextMotion()
        }
        if sideMode && phase = 4
            leadD := !leadD
        phase := Mod(phase,orbit ? 8 : (sideMode ? 4 : 6))+1
        if phase = 1 {
            rawStep := Trim(stepBox.Text)
            if !RegExMatch(rawStep,"^[0-9]{1,4}$") || Integer(rawStep) < 1 {
                phase := 0
                WalkEnd()
                PanelStatus("Enter 1–9999 whole milliseconds.","Invalid step")
                return
            }
            stepMs := Integer(rawStep)
            if jumpMode {
                pauseMs := Max(300,950-stepMs)
                times := [stepMs,pauseMs,stepMs,pauseMs]
            } else if orbit {
                times := [stepMs,180,stepMs,180,stepMs,180,stepMs,180]
            } else if shuffleOn && styleId >= 4 {
                plan := plans[styleId-3]
                stepMs := Min(stepMs,plan[1])
                times := [stepMs,plan[2],stepMs,plan[3]]
            } else if sideMode {
                times := [stepMs,300,stepMs,300]
            } else {
                times := [stepMs,300,stepMs,300,rate.Value*2,150]
            }
            cycleMs := 0
            for duration in times
                cycleMs += duration
            if deadline && deadline-DllCall("GetTickCount64","UInt64") < cycleMs+200 {
                phase := 0
                WalkEnd()
                return
            }

            activeBtn := shuffleOn ? mixBtn : jumpMode ? jumpBtn : orbit ? orbitBtn : (sideMode ? adBtn : walkBtn)
            activeBtn.Text := shuffleOn ? (orbit ? "Mix · WASD" : jumpMode ? "Mix · Jump crouch" : "Mix · A/D") : jumpMode ? "Jumping · Click to finish cycle" : orbit ? "Circling · Click to finish loop" : sideMode ? "Strafing · Click to finish pass" : "Stepping · Click to finish pass"
            if shuffleOn && styleId >= 4
                mixBtn.Text := "Mix · " plan[4]
        }
        if Mod(phase,2)
            WalkKey(phase,true)
        if jumpMode && Mod(phase,2) {
            AirKey(1,true)
            SetTimer(DuckAir,-65)
        }
        SetTimer(WalkTick,-times[phase])
    } catch as err {
        detail := "Line " err.Line " · " err.Message
        if err is OSError {
            if err.Number = 5
                detail := "Access denied. Check app permissions."
            else
                detail := "System error " err.Number " · " detail
        }
        StopAll()
        if !ValidGame() {
            WatchGame()
            PanelStatus("Window lost. Rebind with Ctrl+Alt+F7.")
        } else
            PanelStatus("Movement stopped · " detail)
    }
}
PlanR(*) {
    global state,autoR,gapR,busyR
    Critical()
    SetTimer(AutoReload,0)
    if !downHeld && autoR.Value && state[1] && !busyR && ValidGame()
        SetTimer(AutoReload,-(Integer(gapR.Text)*1000))
}
AutoReload() {
    global state,autoR
    Critical()
    if state[1] && autoR.Value
        ReloadOnce()
}
ReloadOnce(*) {
    global state,busyR,rHeld,oneR
    Critical()
    if busyR || rHeld
        return
    if !ValidGame() {
        WatchGame()
        PanelStatus("Bind a game window first.")
        return
    }
    busyR := true
    oneR.Text := "Reloading…"
    SetTimer(AutoReload,0)
    SetTimer(RepeatHold,0)
    try {
        if state[1]
            SendAction(1,false)
        SetTimer(PressR,-90)
    } catch {
        StopAll()
    }
}
PressR() {
    global busyR,rHeld,h
    Critical()
    if !busyR || !ValidGame() {
        WatchGame()
        return
    }
    try {
        KeyPost(0x100,0x52,0x00130001)
        rHeld := true
        SetTimer(ReleaseR,-80)
    } catch {
        StopAll()
        PanelStatus("Reload failed. Stop requested.")
    }
}
ReleaseR() {
    global busyR,rHeld,h,waitR
    Critical()
    if !busyR || !rHeld
        return
    if !ValidGame() {
        WatchGame()
        return
    }
    try {
        PostMessage(0x101,0x52,0xC0130001,, "ahk_id " h)
        rHeld := false
        SetTimer(ResumeR,-Round(waitR.Text*1000))
    } catch {
        StopAll()
    }
}
ResumeR() {
    global state,busyR,oneR
    Critical()
    if !busyR
        return
    if !ValidGame() {
        WatchGame()
        return
    }
    busyR := false
    oneR.Text := "Reload now   Ctrl+Alt+R"
    try {
        if state[1] {
            SendAction(1,true)
            SyncHold()
            PlanR()
        }
    } catch {
        StopAll()
    }
}
CancelR() {
    global busyR,rHeld,h,oneR
    Critical()
    SetTimer(AutoReload,0)
    SetTimer(PressR,0)
    SetTimer(ReleaseR,0)
    SetTimer(ResumeR,0)
    busyR := false
    oneR.Text := "Reload now   Ctrl+Alt+R"
    if rHeld && ValidGame() {
        try PostMessage(0x101,0x52,0xC0130001,, "ahk_id " h)
        catch {
            PanelStatus("R still held. Retry Ctrl+Alt+F10.")
            return
        }
    }
    rHeld := false
}
JumpSwitch(*) {
    StartMotion(true,false,true)
}
AirKey(i,down) {
    global airHeld,h
    if !ValidGame()
        throw Error("Window closed")
    vk := i = 1 ? 0x20 : 0x11
    scan := i = 1 ? 0x390001 : 0x1D0001
    KeyPost(down ? 0x100 : 0x101,vk,down ? scan : (scan | 0xC0000000))
    airHeld[i] := down
}
DuckAir() {
    global jumpMode
    Critical()
    if !jumpMode || !ValidGame() {
        ReleaseAir()
        return
    }
    try {
        AirKey(2,true)
        AirKey(1,false)
        SetTimer(ReleaseAir,-400)
    } catch {
        WalkEnd()
        PanelStatus("Jump failed. Stopping movement.")
    }
}
ReleaseAir() {
    global airHeld
    Critical()
    SetTimer(DuckAir,0)
    SetTimer(ReleaseAir,0)
    for i,held in airHeld {
        if !held
            continue
        if !ValidGame() {
            airHeld[i] := false
            continue
        }
        try AirKey(i,false)
        catch {
            SetTimer(WalkTick,0)
            PanelStatus("Release failed. Retry Ctrl+Alt+F10.")
        }
    }
}
EndRun() {
    global circleRun,circleBtn,h
    SetTimer(KeepForward,0)
    SetTimer(ResetForward,0)
    SetTimer(RestartForward,0)
    if circleRun && ValidGame() {
        try PostMessage(0x101,0x57,0xC0110001,, "ahk_id " h " ahk_pid " owner)
        catch {
            circleBtn.Text := "W still held. Press Ctrl+Alt+F10."
            return
        }
    }
    circleRun := false
    circleBtn.Text := "Wide circle + primary   Ctrl+Alt+F2"
}
RunSwitch(*) {
    global circleRun,circleBtn,state,phase,h,owner,leftMode,turnDown
    Critical()
    if downHeld {
        StopActions(true)
        if downHeld || state[1]
            return
    }
    if circleRun {
        StopActions(true)
        return
    }
    if !ValidGame() {
        WatchGame()
        PanelStatus("Bind with Ctrl+Alt+F7 first.")
        return
    }
    if phase {
        PanelStatus("Finish the cycle or press Ctrl+Alt+F10.")
        return
    }
    StopActions(true)
    if state[1] || state[2] || rHeld || airHeld[1] || airHeld[2]
        return
    try {
        leftMode := true
        SendAction(1,true)
        state[1] := true
        circleRun := true
        KeyPost(0x100,0x57,0x00110001)
        SetTimer(KeepForward,300)
        SetTimer(ResetForward,3000)
        circleBtn.Text := "Circling · W resets every 3 s · Click to stop"
        state[2] := true
        turnDown := false
        Pulse()
        RefreshUI()
        PlanR()
    } catch {
        StopAll()
        PanelStatus("Circle failed. Check the game window.")
    }
}
KeepForward() {
    global circleRun,state,h,owner
    Critical()
    if !circleRun || !state[2] {
        SetTimer(KeepForward,0)
        return
    }
    if !ValidGame() {
        WatchGame()
        return
    }
    try KeyPost(0x100,0x57,0x00110001)
    catch {
        StopAll()
        PanelStatus("Forward failed. Stop requested.")
    }
}
ResetForward() {
    global circleRun,state,h,owner
    Critical()
    if !circleRun || !state[2] || !ValidGame()
        return
    SetTimer(KeepForward,0)
    try {
        PostMessage(0x101,0x57,0xC0110001,, "ahk_id " h " ahk_pid " owner)
        SetTimer(RestartForward,-85)
    } catch {
        StopAll()
    }
}
RestartForward() {
    global circleRun,state
    Critical()
    KeepForward()
    if circleRun && state[2] && ValidGame()
        SetTimer(KeepForward,300)
}
MixSwitch(*) {
    StartMotion(true,false,false,true)
}
NextMotion() {
    global orbit,jumpMode,sideMode,leadD
    static lastPick := 0
    global styleId
    limit := extraMove.Value ? 6 : 3

    static remaining := [], oldLimit := 0
    if oldLimit != limit || !remaining.Length {
        remaining := []
        loop limit
            remaining.Push(A_Index)
        oldLimit := limit
    }
    idx := Random(1,remaining.Length)
    if remaining.Length > 1 && remaining[idx] = lastPick
        idx := Mod(idx,remaining.Length)+1
    pick := remaining.RemoveAt(idx)
    styleId := pick
    lastPick := pick
    orbit := pick = 3
    jumpMode := pick = 2
    sideMode := !orbit
    leadD := Random(0,1)
}

MixFire(useLeft,*) {
    global state,phase,shuffleOn,finishStep,leftMode,circleRun,rHeld,airHeld
    Critical()
    if !ValidGame() {
        WatchGame()
        PanelStatus("Bind the game with Ctrl+Alt+F7.")
        return
    }
    if shuffleOn && phase && !finishStep && state[1] && leftMode = useLeft {
        ToggleAction(1)
        MixSwitch()
        return
    }
    if circleRun || (phase && !shuffleOn)
        StopActions(true)
    if circleRun || (phase && !shuffleOn) || rHeld || airHeld[1] || airHeld[2] {
        if !shuffleOn || circleRun {
            PanelStatus("Wait for the current move to finish.")
            return
        }
    }
    if !phase
        MixSwitch()
    if !shuffleOn || !phase
        return
    finishStep := false
    if !state[1] || leftMode != useLeft
        SelectAttack(useLeft)
    if !state[1] || leftMode != useLeft {
        WalkEnd()
        PanelStatus("Fire failed. Movement stopped.")
    }
}
LookMessage(held) {
    global h,owner,lookKey
    idx := lookKey.Value
    vk := [0x22,0x4C,0x56,0x4E][idx]
    sc := [0x01510001,0x260001,0x2F0001,0x310001][idx]
    KeyPost(held ? 0x100 : 0x101,vk,held ? sc : (sc | 0xC0000000))
}
EndDown() {
    global downHeld,downBtn,lookKey
    if downHeld && ValidGame() {
        try LookMessage(false)
        catch {
            downBtn.Text := "Release failed. Press Ctrl+Alt+F10."
            return false
        }
    }
    downHeld := false
    lookKey.Enabled := true
    downBtn.Text := "Look down + alt fire   Ctrl+Alt+B"
    return true
}
DownFire(*) {
    global downHeld,downBtn,lookKey,keyMode,state,phase,circleRun,rHeld,airHeld,leftMode
    Critical()
    if downHeld {
        StopActions(true)
        return
    }
    if !ValidGame() {
        WatchGame()
        PanelStatus("Use Ctrl+Alt+F7 to bind a window.")
        return
    }
    StopActions(true)
    if state[1] || state[2] || phase || circleRun || rHeld || airHeld[1] || airHeld[2]
        return
    try {
        leftMode := false
        LookMessage(true)
        downHeld := true
        lookKey.Enabled := false
        SendAction(1,true)
        state[1] := true
        downBtn.Text := "Looking down + alt fire · Click to stop"
        RefreshUI()
    } catch {
        StopActions(true)
        PanelStatus("Look or fire failed. Check binding.")
    }
}
NowMs() {
    return DllCall("GetTickCount64","UInt64")
}
^!p::{
    SoloToggle()
    KeyWait("p")
}
SoloClear() {
    global soloOn
    SetTimer(SoloCheck,0)
    soloOn := false
}
SoloCheck() {
    global soloOn
    Critical()
    if !soloOn
        return
    if !ValidGame() {
        WatchGame()
        return
    }
    if !deadline || NowMs() >= deadline || !circleRun || !state[1] || !state[2] {
        StopAll()
        PanelStatus("Solo run ended. Check the game.")
    }
}
SoloToggle(*) {
    global soloOn
    Critical()
    if soloOn {
        StopAll()
        return
    }
    if !ValidGame() {
        PanelStatus("In the game, press Ctrl+Alt+F7 first.")
        return
    }
    t := Trim(durationBox.Text)
    if !RegExMatch(t,"^[0-9]{1,4}$") || Integer(t) < 1 || Integer(t) > 1440 {
        PanelStatus("Enter 1–1440 minutes in the panel.")
        return
    }
    StopAll()
    if phase || circleRun || state[1] || state[2] || downHeld || airHeld[1] || airHeld[2] || rHeld {
        PanelStatus("Keys still held. Start canceled.")
        return
    }
    try {
        keyMode.Value := 1
        circleRate.Value := 26
        circleLabel.Text := "Turn 26% · Lower for wider circles"
        StartClock()
        if !deadline
            return
        RunSwitch()
        if !circleRun || !state[1] || !state[2] {
            StopAll()
            PanelStatus("Start failed. Check binding.")
            return
        }
        soloOn := true
        PanelStatus("Solo circle · Ctrl+Alt+P to stop")
        SetTimer(SoloCheck,250)
    } catch {
        StopAll()
        PanelStatus("Start failed. Releasing keys.")
    }
}

^!t::{
    global testUntil
    if !ValidGame() || visiting {
        PanelStatus("Bind first and wait for the visit to end.")
        return
    }
    testUntil := NowMs()+30000
    PanelStatus("5 s left-click test. Release all controls.")
}
ResetVisit(*) {
    global visitDue,testUntil
    visitDue := testUntil := 0
}
InputBusy() {
    if A_TimeIdlePhysical < 2000
        return true
    loop 254 {
        if DllCall("GetAsyncKeyState","Int",A_Index,"Short") & 0x8000
            return true
    }
    return false
}
CheckVisit() {
    global visitDue,testUntil,visiting
    if visiting
        return
    if !ValidGame() {
        ResetVisit()
        return
    }
    now := NowMs()
    if !visitBox.Value || !(phase || state[1] || state[2] || circleRun || downHeld)
        visitDue := 0
    else if !visitDue
        visitDue := now+300000
    if testUntil && now >= testUntil {
        testUntil := 0
        PanelStatus("Test expired. Retry Ctrl+Alt+T.")
    }
    manual := !!testUntil
    if !manual && (!visitDue || now < visitDue)
        return
    if InputBusy() || busyR || finishStep || (deadline && deadline-now < 8000)
        return
    if !(manual ? testUntil : visitDue)
        return
    visiting := true
    try {
        info := VisitGame(h,owner,manual)
        if !killLocked
            PanelStatus(info)
    } catch as err {
        StopAll()
        PanelStatus("Visit failed. Stopped · " err.Message)
    } finally {
        if !manual && visitDue
            visitDue := NowMs()+300000
        testUntil := 0
        visiting := false
    }
}
PauseForMouse() {
    Critical()
    saved := {walk:!!phase, mix:shuffleOn, side:sideMode, orbit:orbit, jump:jumpMode,
        circle:circleRun, down:downHeld, fire:state[1], left:leftMode, turn:state[2], solo:soloOn}
    SetTimer(SoloCheck,0)
    StopActions(true)
    if phase || state[1] || state[2] || rHeld || airHeld[1] || airHeld[2] || circleRun || downHeld {
        StopAll()
        throw Error("Keys still held. Press Ctrl+Alt+F10.")
    }
    Critical("Off")
    return saved
}
ResumeAfterMouse(saved) {
    Critical()
    if saved.circle {
        RunSwitch()
        if saved.solo && soloOn
            SetTimer(SoloCheck,250)
    } else if saved.down {
        DownFire()
    } else {
        if saved.walk {
            StartMotion(saved.side,saved.orbit,saved.jump,saved.mix)
            if !phase
                return false
        } else if saved.turn
            ToggleAction(2)
        if saved.fire
            SelectAttack(saved.left)
    }
    return !!state[1] = saved.fire && !!state[2] = saved.turn && !!phase = saved.walk
}
GameReady(game,pid,manual) {
    return (manual ? testUntil : visitDue) && game = h && pid = owner && ValidGame()
        && WinActive(game) && (!deadline || NowMs() < deadline)
}
ReturnWindow(prev,prevPid,game,pid) {
    target := "ahk_id " prev " ahk_pid " prevPid
    loop 3 {
        if !WinExist(target)
            return false
        if WinActive(target)
            return true
        if !WinActive("ahk_id " game " ahk_pid " pid)
            return false
        try {
            WinActivate(target)
            if WinWaitActive(target,,0.45) {
                Sleep(100)
                if WinActive(target)
                    return true
            }
        }
        Sleep(80)
    }
    return !!WinActive(target)
}
VisitGame(game,pid,manual) {
    CoordMode("Mouse","Screen")
    prev := WinExist("A")
    if !prev || !game || !WinExist("ahk_id " game " ahk_pid " pid)
        return "Window unavailable. Canceled."
    prevPid := WinGetPID(prev)
    switched := prev != game
    minimized := WinGetMinMax(game) = -1
    MouseGetPos(&oldX,&oldY)
    if InputBusy() || !WinActive(prev) || !(manual ? testUntil : visitDue)
        return "Skipped due to input or stop."
    done := restored := false
    shots := 0
    began := NowMs()
    saved := PauseForMouse()
    try {
        if minimized
            WinRestore(game)
        if switched && WinActive(prev)
            WinActivate(game)
        if WinWaitActive(game,,1.2) {
            start := NowMs()
            finish := start+5000
            nextShot := start+300
            Sleep(150)
            if killBox.Value && GameReady(game,pid,manual) {
                KillTick()
                if killHits = 1 {
                    Sleep(150)
                    KillTick()
                }
            }
            while GameReady(game,pid,manual) {
                now := NowMs()
                if A_TimeIdlePhysical < now-began
                    break
                if now >= finish {
                    done := shots > 0
                    break
                }
                WinGetClientPos(&x,&y,&w,&ht,game)
                if w < 320 || ht < 200
                    break
                if killBox.Value && killHits {
                    Sleep(60)
                    continue
                }
                dx := Round(34*Sin((now-start)*0.004))
                if !GameReady(game,pid,manual)
                    break
                MouseMove(x+w//2+dx,y+ht//2,0)
                if now >= nextShot {
                    Critical()
                    try {
                        MouseGetPos(&mx,&my,&under)
                        if under != game || Abs(mx-x-w//2) > 65 || Abs(my-y-ht//2) > 40
                            break
                        if !GameReady(game,pid,manual) || A_TimeIdlePhysical < NowMs()-began
                            break
                        Click("Left")
                        shots += 1
                        nextShot := now+460
                    } finally {
                        Critical("Off")
                    }
                }
                Sleep(Min(65,Max(1,finish-NowMs())))
            }
        }
    } finally {
        restored := !switched || ReturnWindow(prev,prevPid,game,pid)
        if restored && WinActive(prev) {
            if minimized && WinExist("ahk_id " game " ahk_pid " pid)
                try WinMinimize(game)
            if A_TimeIdlePhysical >= NowMs()-began && WinActive(prev)
                try MouseMove(oldX,oldY,0)
        }
    }
    Critical()
    if !restored {
        StopAll()
        return "Focus changed or return failed. Stopped."
    }
    if !(manual ? testUntil : visitDue) || !ValidGame() || (deadline && NowMs() >= deadline) {
        StopAll()
        return "Stopped. Background actions remain off."
    }
    if !done {
        StopAll()
        return "Visit interrupted. Stopped. Check focus."
    }
    if switched && !manual
        SetVisitCount(visitCount+1)
    if state[1] || state[2] || phase || circleRun || downHeld || !ResumeAfterMouse(saved) {
        StopAll()
        return "Could not resume. Stopped."
    }
    return (switched ? "Window restored" : "Already in game") " · Left clicks " shots
}
SetVisitCount(value) {
    global visitCount
    visitCount := value
    visitLabel.Text := "Visits " visitCount
}

ResetFive(*) {
    global fiveKeys,mousePosts
    Critical()
    fiveKeys := mousePosts := 0
}
KeyPost(msg,vk,bits) {
    global fiveKeys,mousePosts
    target := "ahk_id " h " ahk_pid " owner
    if !ValidGame()
        throw Error("Bound window lost")
    PostMessage(msg,vk,bits,,h)

    if msg != 0x100 || !fiveBox.Value
        return
    fiveKeys += 1
    if Mod(fiveKeys,5)
        return
    try {
        if !ValidGame() || WinGetMinMax(target) = -1
            throw Error("Window unavailable")
        WinGetClientPos(,,&cw,&ch,target)
        if cw < 320 || ch < 200
            throw Error("Window too small")

        offset := [12,24,12,0,-12,-24,-12,0][Mod(mousePosts,8)+1]
        flags := state[1] && !keyMode.Value ? (leftMode ? 1 : 2) : 0
        PostMessage(0x0200,flags,((ch//2)<<16) | (cw//2+offset),,target)
        mousePosts += 1
    } catch {
        return
    }
}
PanelStatus(message, heading := "") {
    statusLine.Value := heading != "" ? heading " · " message : message
}

RecordKills(score,finalStop := false) {
    global sampleDue,sampleValue
    now := NowMs()
    if !sampleDue
        sampleDue := now+300000
    if now < sampleDue && !finalStop && (sampleValue != "" || score < 0)
        return
    if score < 0 {
        sampleText.Text := sampleValue = "" ? "5 min · No reading" : "Last " sampleValue " *"
        return
    }
    sampleValue := score " · " FormatTime(,"HH:mm")
    sampleText.Text := (finalStop ? "Stop " : "Log ") sampleValue
    if now >= sampleDue
        sampleDue += 300000*(1+(now-sampleDue)//300000)
}
ResetKills(*) {
    global sampleDue,sampleValue
    sampleValue := ""
    sampleDue := NowMs()+300000
    sampleText.Text := killBox.Value ? "5 min · Waiting" : "Logging off"
    global killHits,killLast,killLocked,killAnchor,killEpoch
    killHits := 0
    killLast := -1
    killLocked := false
    killAnchor := 0
    killEpoch += 1
    killText.Text := killBox.Value ? "Live · Waiting" : "Off"
}
KillTick() {
    global killHits,killLast,killLocked,killReading
    if !killBox.Value || killReading || !ValidGame()
        return
    running := visiting || state[1] || state[2] || phase || circleRun || downHeld || busyR || deadline || soloOn
    if killLocked && !state[1] && !phase && !state[2] && !testUntil && !visitDue && !deadline
        return
    bound := h
    epoch := killEpoch
    killReading := true
    try {
        score := -1
        try score := GrabKill(bound)
        catch as err {
            killHits := 0
            RecordKills(-1)
            killText.Text := "Read error L" err.Line
            PanelStatus("L" err.Line " " err.Message)
            return
        }
        if epoch != killEpoch || h != bound || !ValidGame() || !killBox.Value
            return
        RecordKills(score)
        if score < 0 {
            killHits := 0
            killLocked := false
            killText.Text := hudSource " " HudError(score)
            return
        }
        killHits := score >= 5000 ? (score >= killLast ? killHits+1 : 1) : 0
        killLast := score
        if score < 5000
            killLocked := false
        killText.Text := hudSource " · Kills " score
        if killHits >= 2 && (running || testUntil) {
            Critical()
            RecordKills(score,true)
            killLocked := true
            StopAll()
            failed := state[1] || state[2] || phase || circleRun || downHeld || rHeld || airHeld[1] || airHeld[2]
            killText.Text := score (failed ? " · Release failed" : " · Stopped")
            PanelStatus(failed ? "Retry release with Ctrl+Alt+F10." : "5,000 kills reached. Actions and timer stopped.")
        }
    } finally {
        killReading := false
    }
}
^!y::{
    global hudDump
    if !ValidGame() || !WinActive(h) {
        PanelStatus("Press Ctrl+Alt+Y in the bound game.")
        return
    }
    if visiting || killReading {
        PanelStatus("Capture busy. Try again shortly.")
        return
    }
    Critical()
    hudDump := true
    try {
        value := GrabKill(h)
        PanelStatus((value <= -2 && value >= -4 ? "Not saved · " : "HUD saved · ") (value >= 0 ? value : HudError(value)))
    } catch as err {
        PanelStatus("Capture failed L" err.Line " " err.Message)
    } finally {
        hudDump := false
    }
}
HudError(code) {
    switch code {
        case -2: return "Minimized"
        case -3: return "Window too small"
        case -4: return "Capture failed"
        case -5: return "Black frame"
        case -6: return "No HUD title"
        default: return "Unclear digits"
    }
}
SaveHud(p,w,ht) {
    strip := Min(w,640)
    off := (w-strip)//2
    size := strip*ht*4
    hdr := Buffer(54,0)
    NumPut("UShort",0x4D42,"UInt",54+size,"UInt",0,"UInt",54,hdr)
    NumPut("UInt",40,"Int",strip,"Int",-ht,"UShort",1,"UShort",32,"UInt",0,"UInt",size,hdr,14)
    out := FileOpen(A_ScriptDir "\TOTAL_KILL_" FormatTime(,"yyyyMMdd_HHmmss") ".bmp","w","CP0")
    try {
        out.RawWrite(hdr,54)
        data := Buffer(size)
        loop ht
            DllCall("Ntdll\RtlMoveMemory","Ptr",data.Ptr+(A_Index-1)*strip*4,"Ptr",p+4*((A_Index-1)*w+off),"UPtr",strip*4)
        out.RawWrite(data,size)
    } finally {
        out.Close()
    }
}
HudVisible(hwnd,sx,sy,w) {
    for delta in [-125,-75,-45] {
        point := ((sy+31)<<32) | ((sx+w//2+delta) & 0xFFFFFFFF)
        found := DllCall("User32\WindowFromPoint","Int64",point,"Ptr")
        if !found || DllCall("User32\GetAncestor","Ptr",found,"UInt",2,"Ptr") != hwnd
            return false
    }
    return true
}
GrabKill(hwnd) {
    global hudSource
    hudSource := ""
    if WinGetMinMax(hwnd) = -1
        return -2
    WinGetClientPos(&sx,&sy,&w,&ch,hwnd)
    if w < 300 || ch < 90
        return -3
    ht := Min(160,ch)
    head := Buffer(40,0)
    NumPut("UInt",40,"Int",w,"Int",-ht,"UShort",1,"UShort",32,head)
    dc := DllCall("Gdi32\CreateCompatibleDC","Ptr",0,"Ptr")
    if !dc
        return -4
    bmp := old := screen := ptr := 0
    try {
        bmp := DllCall("Gdi32\CreateDIBSection","Ptr",dc,"Ptr",head,"UInt",0,"Ptr*",&ptr,"Ptr",0,"UInt",0,"Ptr")
        if !bmp || !ptr
            return -4
        old := DllCall("Gdi32\SelectObject","Ptr",dc,"Ptr",bmp,"Ptr")
        if !old
            return -4
        if hudDump || HudVisible(hwnd,sx,sy,w) {
            hudSource := "Screen"
            screen := DllCall("User32\GetDC","Ptr",0,"Ptr")
            if !screen || !DllCall("Gdi32\BitBlt","Ptr",dc,"Int",0,"Int",0,"Int",w,"Int",ht,"Ptr",screen,"Int",sx,"Int",sy,"UInt",0x40CC0020)
                return -4
        } else {
            hudSource := "BG"
            if !DllCall("User32\PrintWindow","Ptr",hwnd,"Ptr",dc,"UInt",3)
                return -4
        }
        DllCall("Gdi32\GdiFlush")
        if hudDump
            SaveHud(ptr,w,ht)
        loop 18 {
            line := ptr+4*w*(A_Index*4)+1
            loop 60 {
                if NumGet(line+4*(w//2-122+4*A_Index),"UChar") > 32
                    return ReadTotal(ptr,w,ht)
            }
        }
        return -5
    } finally {
        if screen
            DllCall("User32\ReleaseDC","Ptr",0,"Ptr",screen)
        if old
            DllCall("Gdi32\SelectObject","Ptr",dc,"Ptr",old,"Ptr")
        if bmp
            DllCall("Gdi32\DeleteObject","Ptr",bmp)
        DllCall("Gdi32\DeleteDC","Ptr",dc)
    }
}


TitleErrors(p,w,x,y,z,limit) {
    static rows := ["1111011101111011010000001010101000000","0110100100100011010000001100101001100","0110111100100100111110001010101110111"]
    bad := 0
    for j,row in rows {
        base := p+4*w*(y+Round((3*j-18)*z))+1
        loop 37 {
            pixel := NumGet(base+4*(x+Round((2*A_Index-13)*z)),"UChar")
            if (pixel > 90) != Integer(SubStr(row,A_Index,1)) {
                bad += 1
                if bad > limit
                    return bad
            }
        }
    }
    return bad
}
ReadTotal(p,w,ht) {
    global killAnchor
    if IsObject(killAnchor) {
        a := killAnchor
        if a.w = w && a.ht = ht && TitleErrors(p,w,a.x,a.y,a.z,19) <= 19
            return ReadDigits(p,w,a.x,a.y,a.z)
        killAnchor := 0
    }

    best := 20
    for z in [1.0,1.25,1.5,0.8,2.0,0.9,1.1,1.2] {
        cx := w//2-Round(115*z)
        cy := Round(29*z)
        if cx-32 < Ceil(12*z) || cx+32+Ceil(64*z) >= w || cy+37+Ceil(22*z) >= ht
            continue
        loop 48 {
            y := cy+A_Index-11
            if y < Ceil(15*z)
                continue
            row := p+4*w*(y-Round(15*z))+1
            loop 65 {
                x := cx+A_Index-33
                if NumGet(row+4*(x-Round(11*z)),"UChar") <= 90 || NumGet(row+4*(x+Round(35*z)),"UChar") > 90
                    continue
                err := TitleErrors(p,w,x,y,z,best-1)
                if err < best {
                    best := err
                    killAnchor := {w:w,ht:ht,x:x,y:y,z:z}
                    if !err
                        return ReadDigits(p,w,x,y,z)
                }
            }
        }
        if best <= 6
            break
    }
    return IsObject(killAnchor) ? ReadDigits(p,w,killAnchor.x,killAnchor.y,killAnchor.z) : -6
}
ReadDigits(p,w,x,y,z) {
    static probes := [[7,1],[2,7],[11,7],[8,10],[2,13],[11,13],[7,20],[6,17]]
    static codes := Map(0x77,0,0x12,1,0x5D,2,0x5B,3,0x3A,4,0x6B,5,0x6F,6,0x52,7,0x7F,8,0x7B,9)
    total := 0
    seen := false
    loop 4 {
        col := (A_Index-1)*16
        mask := 0
        for point in probes {
            pos := (y+Round(point[2]*z))*w+x+Round((col+point[1])*z)
            bit := NumGet(p+4*pos+1,"UChar") > 150
            mask := (mask << 1) | bit
        }

        if !mask {
            lit := 0
            loop 5 {
                rowPtr := p+4*w*(y+Round((A_Index*4-2)*z))+1
                loop 7
                    lit += NumGet(rowPtr+4*(x+Round((col+A_Index*2-1)*z)),"UChar") > 150
            }
            if !lit && !seen
                continue
            if !lit
                return -1
        }
        seen := true
        code := mask >> 1
        if (mask & 1) && !(code & 4) && (code & 0x50) = 0x50
            digit := 7
        else if codes.Has(code)
            digit := codes[code]
        else
            return -1
        total := 10*total+digit
    }
    return seen ? total : -1
}




