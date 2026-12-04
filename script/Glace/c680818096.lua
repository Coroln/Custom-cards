-- Halbert of Sanctuus
local s,id=GetID()
function s.initial_effect(c)
    -- Activate
    aux.AddEquipProcedure(c,nil,s.filter)
    -- Increase ATK by 700
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_EQUIP)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(700)
    c:RegisterEffect(e1)
    -- Draw 1 card if equipped monster destroys a DARK monster by battle
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_DRAW)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_BATTLE_DESTROYING)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCondition(s.drcon)
    e2:SetTarget(s.drtg)
    e2:SetOperation(s.drop)
    c:RegisterEffect(e2)
end
-- Can only equip to a LIGHT monster you control
function s.filter(c)
    return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_LIGHT)
end
-- Check if equipped monster destroyed a DARK monster by battle
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
    local ec=e:GetHandler():GetEquipTarget()
    local tc=eg:GetFirst()
    return ec and tc==ec and tc:IsRelateToBattle()
        and tc:GetBattleTarget()
        and tc:GetBattleTarget():IsAttribute(ATTRIBUTE_DARK)
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
    Duel.SetTargetPlayer(tp)
    Duel.SetTargetParam(1)
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
    local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
    local ct=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
    if ct>0 then
        Duel.Draw(p,ct,REASON_EFFECT)
    end
end

