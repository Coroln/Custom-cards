-- Palor, Adventurous Akorédo
local s,id=GetID()

function s.initial_effect(c)
    -- ATK effect when declaring an attack
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_ATKCHANGE)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_ATTACK_ANNOUNCE)
    e1:SetOperation(s.atkop)
    c:RegisterEffect(e1)

    -- GY effect: Toss a coin
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id)
    e2:SetTarget(s.gytg)
    e2:SetOperation(s.gyop)
    c:RegisterEffect(e2)
end

-- Attack effect
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
    local coin=Duel.TossCoin(tp,1)
    if coin==COIN_HEADS then
        -- Heads: Double ATK until end of turn
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_SET_ATTACK_FINAL)
        e1:SetValue(c:GetAttack()*2)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        c:RegisterEffect(e1)
    else
        -- Tails: Discard 1 card, otherwise send this card to GY
        if Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
            local g=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil)
            Duel.SendtoGrave(g,REASON_EFFECT+REASON_DISCARD)
        else
            Duel.SendtoGrave(c,REASON_EFFECT)
        end
    end
end

-- GY effect target
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
end

-- GY effect operation
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_GRAVE) then return end
    local coin=Duel.TossCoin(tp,1)
    if coin==COIN_HEADS then
        -- Heads: Special Summon this card
        if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and c:IsCanBeSpecialSummoned(e,0,tp,false,false) then
            Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
        end
    else
        -- Tails: Banish this card
        Duel.Remove(c,POS_FACEUP,REASON_EFFECT)
    end
end


