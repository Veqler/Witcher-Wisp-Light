// Witcher Wisp Light: stock particles and point light with mounted travel settings.
@addField(W3PlayerWitcher) var wwlEntity : CEntity;
@addField(W3PlayerWitcher) var wwlVisual : CEntity;
@addField(W3PlayerWitcher) var wwlLight : CLightComponent;
@addField(W3PlayerWitcher) var wwlDown : bool;
@addField(W3PlayerWitcher) var wwlShown : bool;
@addField(W3PlayerWitcher) var wwlVisualPending : bool;

@addField(W3PlayerWitcher) var wwlFloatPosition : Vector;
@addField(W3PlayerWitcher) var wwlFloatVelocity : Vector;
@addField(W3PlayerWitcher) var wwlFloatPhase : float;
@addField(W3PlayerWitcher) var wwlLastAnchor : Vector;
@addField(W3PlayerWitcher) var wwlCourse : Vector;
@addField(W3PlayerWitcher) var wwlStraightTime : float;
@addField(W3PlayerWitcher) var wwlLastSpeed : float;
@addField(W3PlayerWitcher) var wwlLead : float;
@addField(W3PlayerWitcher) var wwlBoat : bool;
@addField(W3PlayerWitcher) var wwlRearEntity : CEntity;
@addField(W3PlayerWitcher) var wwlRearLight : CLightComponent;
@addField(W3PlayerWitcher) var wwlMounted : bool;
@addField(W3PlayerWitcher) var wwlTravelLight : bool;

@addMethod(W3PlayerWitcher)
function WWL_IsMounted() : bool
{
    var horse : CNewNPC;
    horse = GetHorseCurrentlyMounted();
    if (horse) return true;
    return false;
}

@addMethod(W3PlayerWitcher)
function WWL_IsBoating() : bool
{
    var boat : W3Boat;
    boat = (W3Boat)GetUsedVehicle();
    if (boat) return IsOnBoat();
    return false;
}

@addMethod(W3PlayerWitcher)
function WWL_TravelTarget() : Vector
{
    var horse : CNewNPC;
    var boat : W3Boat;
    var position : Vector;
    if (wwlBoat)
    {
        boat = (W3Boat)GetUsedVehicle();
        if (boat)
        {
            position = boat.GetWorldPosition() + boat.GetWorldForward() * 6.5;
            position.Z += 4.0;
            return position;
        }
    }
    horse = GetHorseCurrentlyMounted();
    if (!horse)
    {
        position = GetWorldPosition() + GetWorldForward() * (-0.45 + wwlLead * 1.65);
        position.Z += 2.20 + wwlLead * 0.35;
        return position;
    }
    position = horse.GetWorldPosition() + horse.GetWorldForward() * (2.60 + wwlLead * 1.50);
    position.Z += 3.05;
    return position;
}

@addMethod(W3PlayerWitcher)
function WWL_FloatOnVehicle(delta : float)
{
    var target, difference, anchor, anchorVelocity, course, desired, change, side : Vector;
    var step, speed, distance, magnitude, alignment, wantedLead : float;
    var horse : CNewNPC;
    step = ClampF(delta, 0.001, 0.05);
    anchor = GetWorldPosition();
    course = GetWorldForward();
    horse = GetHorseCurrentlyMounted();
    if (horse)
    {
        anchor = horse.GetWorldPosition();
        course = horse.GetWorldForward();
    }
    anchorVelocity = (anchor - wwlLastAnchor) / step;
    speed = SqrtF(VecDot(anchorVelocity, anchorVelocity));
    alignment = VecDot2D(course, wwlCourse);
    wantedLead = 0.0;
    if (wwlMounted)
    {
        // A strong acceleration starts the straight-run window.
        if (alignment < 0.94 || speed < 6.0)
        {
            wwlStraightTime = 0.0;
            wwlCourse = course;
        }
        else if (wwlStraightTime > 0.0 || (speed - wwlLastSpeed) / step > 1.5)
            wwlStraightTime += step;
        if (wwlStraightTime > 2.0) wantedLead = 1.0;
    }
    else if (!wwlBoat && GetIsSprinting() && GetSprintingTime() > 2.0)
        wantedLead = 1.0;
    wwlLead += (wantedLead - wwlLead) * ClampF(step * 2.0, 0.0, 1.0);
    wwlLastAnchor = anchor;
    wwlLastSpeed = speed;
    target = WWL_TravelTarget();
    wwlFloatPhase += step;
    if (wwlBoat)
        target.Z += SinF(wwlFloatPhase * 1.1) * 0.025;
    else
        target.Z += SinF(wwlFloatPhase * 2.0) * 0.06;
    difference = target - wwlFloatPosition;
    distance = SqrtF(VecDot(difference, difference));
    desired = anchorVelocity + difference * 3.0;
    magnitude = SqrtF(VecDot(desired, desired));
    if (magnitude > 22.0) desired = desired * (22.0 / magnitude);
    // Bend a return behind the current flight direction into a side arc.
    if (VecDot(wwlFloatVelocity, desired) < 0.0 && distance > 0.6)
    {
        side = Vector(-wwlFloatVelocity.Y, wwlFloatVelocity.X, 0.0);
        if (VecDot(side, difference) < 0.0) side = side * -1.0;
        desired += VecNormalize(side) * 5.0;
    }
    change = (desired - wwlFloatVelocity) * 4.0;
    magnitude = SqrtF(VecDot(change, change));
    if (magnitude > 18.0) change = change * (18.0 / magnitude);
    wwlFloatVelocity += change * step;
    wwlFloatPosition += wwlFloatVelocity * step;
    wwlEntity.Teleport(wwlFloatPosition);
    if (wwlVisual) wwlVisual.Teleport(wwlLight.GetWorldPosition());
}

@addMethod(W3PlayerWitcher)
function WWL_GetOffset(mounted : bool) : Vector
{
    if (mounted)
        return Vector(0.0, 2.20, 3.05);
    return Vector(0.0, -0.45, 2.20);
}

@addMethod(W3PlayerWitcher)
function WWL_UpdateTravelLight(travel : bool)
{
    if (travel)
    {
        wwlLight.brightness = 132.0;
        wwlLight.radius = 27.0;
    }
    else
    {
        wwlLight.brightness = 88.0;
        wwlLight.radius = 18.0;
    }
    wwlTravelLight = travel;
}

@addMethod(W3PlayerWitcher)
function WWL_Clear()
{
    if (wwlRearEntity)
    {
        wwlRearEntity.StopAllEffects();
        wwlRearEntity.BreakAttachment();
        wwlRearEntity.Destroy();
    }
    wwlRearEntity = NULL;
    wwlRearLight = NULL;
    if (wwlVisual)
    {
        wwlVisual.DestroyEffect('fx');
        wwlVisual.StopAllEffects();
        wwlVisual.BreakAttachment();
        wwlVisual.Destroy();
    }
    wwlVisual = NULL;
    wwlVisualPending = false;
    if (wwlEntity)
    {
        wwlEntity.StopAllEffects();
        wwlEntity.BreakAttachment();
        wwlEntity.Destroy();
    }
    wwlEntity = NULL;
    wwlLight = NULL;
    wwlShown = false;
}

@addMethod(W3PlayerWitcher)
function WWL_Toggle()
{
    var resource : CEntityTemplate;
    var position : Vector;
    var rotation : EulerAngles;
    var component : CComponent;
    var mesh : CDrawableComponent;
    var meshes : array<CComponent>;
    var i : int;
    var offset : Vector;
    if (wwlEntity)
    {
        WWL_Clear();
        return;
    }
    resource = (CEntityTemplate)LoadResource("items\work\lantern_dwarf_01\lantern_dwarf_01.w2ent", true);
    if (!resource)
        return;
    wwlMounted = WWL_IsMounted();
    wwlBoat = WWL_IsBoating();
    offset = WWL_GetOffset(wwlMounted);
    position = GetWorldPosition() + GetWorldForward() * offset.Y;
    position.Z += offset.Z;
    if (wwlMounted || wwlBoat) position = WWL_TravelTarget();
    wwlFloatPosition = position;
    wwlFloatVelocity = Vector(0.0, 0.0, 0.0);
    wwlFloatPhase = 0.0;
    wwlLastAnchor = GetWorldPosition();
    wwlCourse = GetWorldForward();
    wwlStraightTime = 0.0;
    wwlLastSpeed = 0.0;
    wwlLead = 0.0;
    rotation = EulerAngles(0.0, GetHeading(), 0.0);
    wwlEntity = theGame.CreateEntity(resource, position, rotation, false, false, true, PM_DontPersist);
    if (!wwlEntity)
        return;
    wwlEntity.StopAllEffects();
    component = wwlEntity.GetComponent("lantern_dwarf");
    mesh = (CDrawableComponent)component;
    if (mesh) mesh.SetVisible(false);
    meshes = wwlEntity.GetComponentsByClassName('CMeshComponent');
    for (i = 0; i < meshes.Size(); i += 1)
    {
        mesh = (CDrawableComponent)meshes[i];
        if (mesh) mesh.SetVisible(false);
    }
    component = wwlEntity.GetComponent("hinge_lantern_dwarf");
    if (component) component.SetEnabled(false);
    component = wwlEntity.GetComponent("CSpotLightComponent0");
    if (component) component.SetEnabled(false);
    wwlLight = (CLightComponent)wwlEntity.GetComponent("CPointLightComponent0");
    if (!wwlLight)
    {
        WWL_Clear();
        return;
    }
    wwlLight.SetEnabled(false);
    WWL_UpdateTravelLight(wwlMounted || IsOnBoat());
    wwlLight.color = Color(255, 224, 180, 255);
    wwlLight.shadowCastingMode = LSCM_None;
    wwlLight.SetEnabled(true);
    wwlShown = true;
    wwlVisualPending = true;
    if (wwlBoat) WWL_CreateRearLight();
}

@addMethod(W3PlayerWitcher)
function WWL_CreateRearLight()
{
    var resource : CEntityTemplate;
    var component : CComponent;
    var mesh : CDrawableComponent;
    var meshes : array<CComponent>;
    var i : int;
    resource = (CEntityTemplate)LoadResource("items\work\lantern_dwarf_01\lantern_dwarf_01.w2ent", true);
    if (!resource) return;
    wwlRearEntity = theGame.CreateEntity(resource, GetWorldPosition(), GetWorldRotation(), false, false, true, PM_DontPersist);
    if (!wwlRearEntity) return;
    if (!wwlRearEntity.CreateAttachment(this, 'None', Vector(0.0, -0.45, 2.20), EulerAngles(0.0, 0.0, 0.0)))
    {
        wwlRearEntity.Destroy();
        wwlRearEntity = NULL;
        return;
    }
    wwlRearEntity.StopAllEffects();
    component = wwlRearEntity.GetComponent("lantern_dwarf");
    mesh = (CDrawableComponent)component;
    if (mesh) mesh.SetVisible(false);
    meshes = wwlRearEntity.GetComponentsByClassName('CMeshComponent');
    for (i = 0; i < meshes.Size(); i += 1)
    {
        mesh = (CDrawableComponent)meshes[i];
        if (mesh) mesh.SetVisible(false);
    }
    component = wwlRearEntity.GetComponent("hinge_lantern_dwarf");
    if (component) component.SetEnabled(false);
    component = wwlRearEntity.GetComponent("CSpotLightComponent0");
    if (component) component.SetEnabled(false);
    wwlRearLight = (CLightComponent)wwlRearEntity.GetComponent("CPointLightComponent0");
    if (!wwlRearLight)
    {
        WWL_Clear();
        return;
    }
    wwlRearLight.SetEnabled(false);
    wwlRearLight.brightness = 88.0;
    wwlRearLight.radius = 18.0;
    wwlRearLight.color = Color(255, 224, 180, 255);
    wwlRearLight.shadowCastingMode = LSCM_None;
    wwlRearLight.SetEnabled(true);
}

@addMethod(W3PlayerWitcher)
function WWL_CreateVisual()
{
    var emitter : CComponent;
    var resource : CEntityTemplate;
    var position : Vector;
    var rotation : EulerAngles;
    if (wwlVisual || !wwlLight) return;
    resource = (CEntityTemplate)LoadResource("fx\quest\q402\wisp\wisp_cutscene.w2ent", true);
    if (!resource)
    {
        LogChannel('WitcherWispLight', "B3: visual template missing");
        return;
    }
    position = wwlLight.GetWorldPosition();
    rotation = EulerAngles(0.0, GetHeading(), 0.0);
    wwlVisual = theGame.CreateEntity(resource, position, rotation, false, false, true, PM_DontPersist);
    if (!wwlVisual)
    {
        LogChannel('WitcherWispLight', "B3: visual entity creation failed");
        return;
    }
    LogChannel('WitcherWispLight', "B3: visual entity attached after transform update");
    // The stock "fx" FX actually owns particles AND sound tracks.
    // Disable this visual entity's emitter; the accepted main light is separate.
    emitter = wwlVisual.GetComponent("CSoundEmitterComponent0");
    if (emitter) emitter.SetEnabled(false);
    if (!wwlVisual.HasEffect('fx') || !wwlVisual.PlayEffect('fx'))
    {
        LogChannel('WitcherWispLight', "Stock wisp particles effect unavailable; main light retained");
        wwlVisual.Destroy();
        wwlVisual = NULL;
    }
}

@addMethod(W3PlayerWitcher)
timer function WWL_InputTick(delta : float, id : int)
{
    var down, canShow, mounted, boating, travel : bool;
    if (!IsAlive()) WWL_Clear();
    down = theInput.IsActionPressed('WispLightToggle');
    canShow = !theGame.GetGuiManager().IsAnyMenu() && IsAlive()
        && !theGame.IsDialogOrCutscenePlaying() && !theGame.IsCurrentlyPlayingNonGameplayScene();
    if (wwlVisualPending && canShow)
    {
        wwlVisualPending = false;
        WWL_CreateVisual();
    }
    if (down && !wwlDown && canShow && GetBIsInputAllowed())
        WWL_Toggle();
    wwlDown = down;
    if (wwlLight && canShow)
    {
        mounted = WWL_IsMounted();
        boating = WWL_IsBoating();
        travel = mounted || IsOnBoat();
        // Rebuild both attachments once on mounting or dismounting.
        if (wwlMounted != mounted || wwlBoat != boating)
        {
            WWL_Clear();
            WWL_Toggle();
        }
        else if (wwlTravelLight != travel)
        {
            WWL_UpdateTravelLight(travel);
        }
    }
    if (wwlLight && canShow)
        WWL_FloatOnVehicle(delta);
    if (wwlLight && wwlShown != canShow)
    {
        wwlLight.SetEnabled(canShow);
        if (wwlRearLight) wwlRearLight.SetEnabled(canShow);
        if (wwlVisual)
        {
            if (canShow) wwlVisual.PlayEffect('fx');
            else wwlVisual.DestroyEffect('fx');
        }
        wwlShown = canShow;
    }
}

@wrapMethod(W3PlayerWitcher)
function OnSpawned(spawnData : SEntitySpawnData)
{
    wrappedMethod(spawnData);
    WWL_Clear();
    wwlDown = true;
    RemoveTimer('WWL_InputTick');
    AddTimer('WWL_InputTick', 0.016, true);
}

@wrapMethod(W3PlayerWitcher)
function OnDestroyed()
{
    RemoveTimer('WWL_InputTick');
    WWL_Clear();
    wrappedMethod();
}

@wrapMethod(CR4Game)
function OnBeforeWorldChange(worldName : string)
{
    var player : W3PlayerWitcher;
    player = (W3PlayerWitcher)thePlayer;
    if (player) player.WWL_Clear();
    wrappedMethod(worldName);
}
