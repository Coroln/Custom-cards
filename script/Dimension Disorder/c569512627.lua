
--Dimension Disorder, Yolnra
--569512627

local s,id=GetID()

local SET_HYPERCOSMIC=0x4879

function s.initial_effect(c)
	--Pendulum attributes
	Pendulum.AddProcedure(c,false)

    --Pendulum Effect 1:
    --Level 1 DARK Hypercosmic Synchro Monsters inflict piercing damage
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_PIERCE)
    e1:SetRange(LOCATION_PZONE)
    e1:SetTargetRange(LOCATION_MZONE,0)
    e1:SetTarget(s.piertg)
    c:RegisterEffect(e1)

    --Pendulum Effect 2:
    --Banish 1 other card and Special Summon this card
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_PZONE)
    e2:SetCountLimit(1,{id,1})
    e2:SetTarget(s.pentg)
    e2:SetOperation(s.penop)
    c:RegisterEffect(e2)

    --Cannot be Synchro Summoned
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_SPSUMMON_CONDITION)
    e3:SetValue(function(e,se,sp,st)
        return st~=SUMMON_TYPE_SYNCHRO
    end)
    c:RegisterEffect(e3)

	c:AddMustBeSpecialSummoned()
	--Must be Special Summoned (from your Extra Deck) by sending 2 monsters you control with a Level difference of 1 to the GY (1 Tuner and 1 non-Tuner)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.spcon)
	e0:SetTarget(s.sptg)
	e0:SetOperation(s.spop)
	c:RegisterEffect(e0)

    --Banish this card if Special Summoned from Extra Deck
    local e5=Effect.CreateEffect(c)
--    e5:SetDescription(aux.Stringid(id,1))
    e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e5:SetCode(EVENT_SPSUMMON_SUCCESS)
    e5:SetCondition(s.rmcon)
    e5:SetOperation(s.rmop)
    c:RegisterEffect(e5)
    
    --====================================
    --BANISHED EFFECT 1:
    --CHANGE 1 MONSTER'S ATK/DEF TO 0
    --====================================

    local e6=Effect.CreateEffect(c)
    e6:SetDescription(aux.Stringid(id,1))
    e6:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
    e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e6:SetProperty(EFFECT_FLAG_DELAY)
    e6:SetCode(EVENT_REMOVE)
    e6:SetRange(LOCATION_REMOVED)
    e6:SetTarget(s.zerotg)
    e6:SetOperation(s.zeroop)
    c:RegisterEffect(e6)

	--During your Main Phase, except the turn this
	--card was banished: Place it in your Pendulum Zone
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(id,2))
	e7:SetType(EFFECT_TYPE_IGNITION)
	e7:SetRange(LOCATION_REMOVED)
	e7:SetCondition(aux.exccon)
	e7:SetTarget(s.pztg)
	e7:SetOperation(s.pzop)
	c:RegisterEffect(e7)
end

--========================================
--PENDULUM EFFECT
--========================================

--Check Level 1 DARK Hypercosmic Synchro Monsters
function s.piertg(e,c)
    return c:IsFaceup()
        and c:IsType(TYPE_SYNCHRO)
        and c:IsAttribute(ATTRIBUTE_DARK)
        and c:IsLevel(1)
        and c:IsSetCard(SET_HYPERCOSMIC)
end

--Pendulum Effect: Banish another card
function s.penfilter(c)
    return c:IsAbleToRemove()
end

function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.penfilter,tp,LOCATION_ONFIELD,0,1,c) 
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and c:IsCanBeSpecialSummoned(e,0,tp,true,false) end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,LOCATION_ONFIELD,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.penop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(
        tp,s.penfilter,tp,
        LOCATION_ONFIELD,0,
        1,1,c
    )
    local tc=g:GetFirst()
    if tc and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0
        and c:IsRelateToEffect(e) then

        if Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)>0 then
            --Banish this card when it leaves the field
            local e1=Effect.CreateEffect(c)
			e1:SetDescription(3300)
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
            e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
            e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
            e1:SetValue(LOCATION_REMOVED)
            c:RegisterEffect(e1,true)
        end
    end
end

function s.sprfilter(c)
	return c:IsFaceup() and c:IsAbleToGraveAsCost() and c:HasLevel()
end
function s.sprfilter1(c,tp,g,sc)
	local g=Duel.GetMatchingGroup(s.sprfilter,tp,LOCATION_MZONE,0,nil)
	return c:IsType(TYPE_TUNER) and g:IsExists(s.sprfilter2,1,c,tp,c,sc)
end
function s.sprfilter2(c,tp,mc,sc)
	local sg=Group.FromCards(c,mc)
	return (math.abs((c:GetLevel()-mc:GetLevel()))==1) and not c:IsType(TYPE_TUNER) and Duel.GetLocationCountFromEx(tp,tp,sg,sc)>0
end
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local g=Duel.GetMatchingGroup(s.sprfilter,tp,LOCATION_MZONE,0,nil)
	return g:IsExists(s.sprfilter1,1,nil,tp,g,c)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g=Duel.GetMatchingGroup(s.sprfilter,tp,LOCATION_MZONE,0,nil)
	local g1=g:Filter(s.sprfilter1,nil,tp,g,c)
	local mg1=aux.SelectUnselectGroup(g1,e,tp,1,1,nil,1,tp,HINTMSG_TOGRAVE,nil,nil,true)
	if #mg1>0 then
		local mc=mg1:GetFirst()
		local g2=g:Filter(s.sprfilter2,mc,tp,mc,c,mc:GetLevel())
		local mg2=aux.SelectUnselectGroup(g2,e,tp,1,1,nil,1,tp,HINTMSG_TOGRAVE,nil,nil,true)
		mg1:Merge(mg2)
	end
	if #mg1==2 then
		mg1:KeepAlive()
		e:SetLabelObject(mg1)
		return true
	end
	return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	Duel.SendtoGrave(g,REASON_COST)
end

--========================================
--BANISH AFTER EXTRA DECK SUMMON
--========================================

function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsSummonLocation(LOCATION_EXTRA)
end

function s.rmop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.Remove(c,POS_FACEUP,REASON_EFFECT)
    end
end

--========================================
--BANISHED EFFECT 1:
--CHANGE ATK AND DEF TO 0
--========================================

function s.zerofilter(c)
    return c:IsFaceup()
end

function s.zerotg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_MZONE)
            and s.zerofilter(chkc)
    end

    if chk==0 then
        return Duel.IsExistingTarget(s.zerofilter,tp,
            LOCATION_MZONE,LOCATION_MZONE,1,nil)
    end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    Duel.SelectTarget(tp,s.zerofilter,tp,
        LOCATION_MZONE,LOCATION_MZONE,1,1,nil)

    Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,nil,1,
        PLAYER_ALL,0)
    Duel.SetOperationInfo(0,CATEGORY_DEFCHANGE,nil,1,
        PLAYER_ALL,0)
end

function s.zeroop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()

    if tc and tc:IsRelateToEffect(e)
        and tc:IsFaceup() then

        --Set ATK to 0
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_SET_ATTACK_FINAL)
        e1:SetValue(0)
        e1:SetReset(RESET_EVENT|RESETS_STANDARD)
        tc:RegisterEffect(e1)

        --Set DEF to 0
        local e2=Effect.CreateEffect(e:GetHandler())
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
        e2:SetValue(0)
        e2:SetReset(RESET_EVENT|RESETS_STANDARD)
        tc:RegisterEffect(e2)
    end
end

--========================================
--EFFECT 2: PLACE IN PENDULUM ZONE
--========================================

function s.pztg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.CheckLocation(tp,LOCATION_PZONE,0)
            or Duel.CheckLocation(tp,LOCATION_PZONE,1)
    end
end

function s.pzop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end

    if Duel.CheckLocation(tp,LOCATION_PZONE,0)
        or Duel.CheckLocation(tp,LOCATION_PZONE,1) then

        Duel.MoveToField(
            c,tp,tp,LOCATION_PZONE,
            POS_FACEUP,true
        )
    end
end
		