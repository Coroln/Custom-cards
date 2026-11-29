local s,id=GetID()
function s.initial_effect(c)
	--flip
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e2:SetValue(s.defup)
	c:RegisterEffect(e2)
end
s.listed_names={76103675,CARD_POLYMERIZATION}
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local spell=Duel.TossCoin(tp,1)
	if spell==COIN_HEADS then
	local token=Duel.CreateToken(tp,76103675)
	elseif spell==COIN_TAILS then
	local token=Duel.CreateToken(tp,CARD_POLYMERIZATION)
	end
	Duel.SendtoHand(token,nil,REASON_EFFECT)
	local e1=Effect.CreateEffect(c)
end
function s.defup(e,c)
	return Duel.GetMatchingGroupCount(Card.IsCode,c:GetControler(),LOCATION_GRAVE,0,nil,76103675)*400
end