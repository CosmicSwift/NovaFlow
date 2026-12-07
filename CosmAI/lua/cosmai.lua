-- CosmAI Lua integration helpers
local M = {}

M.supported_languages = { "go", "lua", "python", "novaflow" }

function M.validate_language(language)
    for _, supported in ipairs(M.supported_languages) do
        if supported == language then
            return true
        end
    end
    return false
end

function M.request(prompt, language, context)
    if type(prompt) ~= "string" or prompt == "" then
        return nil, "a prompt is required"
    end
    if not M.validate_language(language or "python") then
        return nil, "unsupported language"
    end

    return {
        prompt = prompt,
        language = language or "python",
        context = context or "",
    }
end

return M
