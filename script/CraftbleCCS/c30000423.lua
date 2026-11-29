local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--atkdown
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	--indes
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetValue(s.indes)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1a:SetRange(LOCATION_MZONE)
	e3:SetValue(function(e,te)
		return te:IsActivated() and te:IsMonsterEffect() and te:GetCardAttack()<e:GetHandler():GetAttack()
	end)
	c:RegisterEffect(e3)
end
function s.atkval(e,c)
	local val=math.abs(c:GetBaseDefense()-c:GetBaseAttack())
	return val*-1
end
function s.indes(e,c)
	return c:GetAttack()==e:GetHandler():GetAttack()
end