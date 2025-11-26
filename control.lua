---@class receiver_info
---@field effects ModuleEffects
---@field associated_beacon LuaEntity?

local valid_entity_types = {
    ["assembling-machine"] = true,
    ["rocket-silo"] = true,
    ["furnace"] = true,
    ["mining-drill"] = true,
}

---@param entity LuaEntity
---@return boolean
local function entity_can_receive_effects(entity)
    if not entity.valid then
        return false
    end
    if not valid_entity_types[entity.type] then
        return false
    end
    local proto = entity.prototype
    if not proto.effect_receiver then
        return false
    end
    return proto.effect_receiver.uses_beacon_effects
end

---@param entity LuaEntity ASSUMES THAT `entity_can_receive_effects(entity)` is true and the receiver registry holds the entity
---@return LuaEntity beacon
local function create_beacon_for(entity)
    local beacon = (entity.surface.create_entity{
        name = "internal-direct-effect-beacon",
        position = entity.position,
        force = entity.force,
        raise_built = true,
    }) --[[@as LuaEntity]]
    
    -- storage.receiver_info[entity.unit_number].associated_beacon = beacon

    return beacon
end

---@param table table
---@return boolean
local function is_empty_table(table)
    return next(table) == nil
end

remote.add_interface("direct-assembler-effects", {
    ---@param receiver LuaEntity
    ---@return ModuleEffects
    get_effects = function(receiver)
        ---@type table<integer, receiver_info>
        storage.receiver_registry = storage.receiver_registry or {}

        if entity_can_receive_effects(receiver) then
            local receiver_info = storage.receiver_registry[receiver.unit_number]
            if receiver_info then
                return receiver_info.effects
            else
                return {}
            end
        else
            return {}
        end
    end,

    ---@param receiver LuaEntity
    ---@param effects ModuleEffects
    ---@return boolean successful Whether the entity was able to receive the effect
    set_effects = function (receiver, effects)
        storage.receiver_registry = storage.receiver_registry or {}

        if not entity_can_receive_effects(receiver) then
            return false
        end

        ---@type receiver_info?
        local receiver_info = storage.receiver_registry[receiver.unit_number]
        if not receiver_info then
            receiver_info = {
                effects = {},
            }
            storage.receiver_registry[receiver.unit_number] = receiver_info
        end


        if not is_empty_table(effects) then
            if not receiver_info.associated_beacon then
                receiver_info.associated_beacon = create_beacon_for(receiver)
            end
        end

        -- TODO Empty the inventory and then re-fill it using the appropriate modules
    end
})
