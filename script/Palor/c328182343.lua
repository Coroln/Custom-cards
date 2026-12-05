--Palor, Arcane Akorédo
local s,id=GetID()

function s.initial_effect(c)
    --Xyz Summon
    Xyz.AddProcedure(c,nil,4,2)
    c:EnableReviveLimit()

    --Alternative Xyz Summon
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetRange(LOCATION_EXTRA)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.xyzcon)
    e1:SetOperation(s.xyzop)
    e1:SetValue(SUMMON_TYPE_XYZ)
    c:RegisterEffect(e1)

    --Attach 1 card from GY during Standby Phase
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_LEAVE_GRAVE)
    e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
    e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1)
    e2:SetCondition(s.matcon)
    e2:SetTarget(s.mattg)
    e2:SetOperation(s.matop)
    c:RegisterEffect(e2)

    --Detach 1: Halve ATK/DEF
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCost(s.atkcost)
    e3:SetTarget(s.atktg)
    e3:SetOperation(s.atkop)
    e3:SetCountLimit(1,id+1)
    c:RegisterEffect(e3)

    --Detach 2: Add Normal Spell
    local e4=Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id,2))
    e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCost(s.spcost)
    e4:SetTarget(s.sptg)
    e4:SetOperation(s.spop)
    e4:SetCountLimit(1,id+2)
    c:RegisterEffect(e4)
end

--Alternative Xyz Summon condition
function s.xyzfilter(c,tp,xyzc)
    return c:IsFaceup()
        and c:IsLevel(4)
        and c:IsAttribute(ATTRIBUTE_LIGHT)
        and c:IsRace(RACE_BEASTWARRIOR)
        and c:IsCanBeXyzMaterial(xyzc,tp)
end

function s.xyzcon(e,c,og,min,max)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
        and Duel.IsExistingMatchingCard(
            s.xyzfilter,tp,LOCATION_MZONE,0,1,nil,tp,c
        )
end

function s.xyzop(e,tp,eg,ep,ev,re,r,rp,c,og,min,max)
    local g=Duel.SelectMatchingCard(
        tp,
        aux.NecroValleyFilter(s.xyzfilter),
        tp,LOCATION_MZONE,0,1,1,nil,tp,c
    )
    local tc=g:GetFirst()
    if tc then
        Duel.Overlay(c,g)
    end
end

--Standby Phase material effect
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()==tp
end

function s.matfilter(c)
    return c:IsAbleToChangeControler()
        and not c:IsType(TYPE_TOKEN)
end

function s.mattg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(
            s.matfilter,tp,LOCATION_GRAVE,0,1,nil
        )
    end
end

function s.matop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
    local g=Duel.SelectMatchingCard(
        tp,s.matfilter,tp,LOCATION_GRAVE,0,1,1,nil
    )
    if #g>0 then
        Duel.Overlay(c,g)
    end
end

--Detach 1 material cost
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST)
    end
    e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end

--Halve ATK/DEF target
function s.atkfilter(c)
    return c:IsFaceup()
end

function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsControler(1-tp)
            and chkc:IsLocation(LOCATION_MZONE)
            and s.atkfilter(chkc)
    end
    if chk==0 then
        return Duel.IsExistingTarget(
            s.atkfilter,tp,0,LOCATION_MZONE,1,nil
        )
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    Duel.SelectTarget(
        tp,s.atkfilter,tp,0,LOCATION_MZONE,1,1,nil
    )
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e)
        or not tc:IsFaceup() then return end

    local atk=tc:GetAttack()
    local def=tc:GetDefense()

    if atk>=0 then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_SET_ATTACK_FINAL)
        e1:SetValue(math.floor(atk/2))
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e1)
    end

    if def>=0 then
        local e2=Effect.CreateEffect(e:GetHandler())
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
        e2:SetValue(math.floor(def/2))
        e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e2)
    end
end

--Detach 2 materials cost
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return e:GetHandler():CheckRemoveOverlayCard(tp,2,REASON_COST)
    end
    e:GetHandler():RemoveOverlayCard(tp,2,2,REASON_COST)
end

--Search Normal Spell
function s.spfilter(c)
    return c:IsType(TYPE_SPELL)
        and c:IsType(TYPE_NORMAL)
        and c:IsAbleToHand()
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(
            s.spfilter,tp,LOCATION_DECK,0,1,nil
        )
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(
        tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil
    )
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end

