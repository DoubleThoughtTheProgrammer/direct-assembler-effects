local module_prefix = "internal-direct-module-"
local effects = {
    "consumption",
    "speed",
    "productivity",
    "pollution",
    "quality",
}
local effect_count = #effects
local effect_amounts = {
    -327.68,
    163.84,
    81.92,
    40.96,
    20.48,
    10.24,
    5.12,
    2.56,
    1.28,
    0.64,
    0.32,
    0.16,
    0.08,
    0.04,
    0.02,
    0.01
}
local effect_amount_count = #effect_amounts
for _, effect in ipairs(effects) do
    for idx, amount in ipairs(effect_amounts) do
        ---@type data.ModulePrototype
        local module = {
            type = "module",
            name = module_prefix .. effect .. "-" .. idx,
            category = "internal-" .. effect,
            tier = idx,
            stack_size = 1,
            effect = {
                [effect] = amount
            },
            hidden = true,
        }
        data:extend { module }
    end
end

---@type data.BeaconPrototype
local beacon = {
    type = "beacon",
    name = "internal-direct-effect-beacon",
    energy_usage = "0",
    energy_source = { type = "void" },
    supply_area_distance = 0,
    distribution_effectivity = 1,
    distribution_effectivity_bonus_per_quality_level = 0,
    module_slots = effect_count * effect_amount_count,
    flags = {
        "placeable-player",
        "not-rotatable",
        "not-repairable",
        "not-on-map",
        "not-deconstructable",
        "not-blueprintable",
        "hide-alt-info",
        "not-flammable",
        "no-automated-item-removal",
        "no-automated-item-insertion",
        "no-copy-paste",
        "not-selectable-in-game",
        "not-upgradable",
        "not-in-kill-statistics",
    },
    collision_mask = { layers = {} },
    allow_copy_paste = false,
    selectable_in_game = false,
    hidden = true,
}
data:extend{beacon}
