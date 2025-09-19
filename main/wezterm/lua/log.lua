#!/usr/bin/env lua

-- Processador CERO com agrupamento, EMOJIS e CORES ANSI para extensão .log

local level_map = {
    ERROR = "ERR",
    WARN = "WRN", 
    INFO = "INF",
    DEBUG = "DBG",
    TRACE = "TRC"
}

-- Cores ANSI reais para terminal
local colors = {
    reset = "\27[0m",
    red = "\27[31m",
    green = "\27[32m",
    yellow = "\27[33m",
    blue = "\27[34m",
    magenta = "\27[35m",
    cyan = "\27[36m",
    white = "\27[37m",
    bold = "\27[1m",
    dim = "\27[2m"
}

-- Emojis por categoria
local emojis = {
    error = "❌",
    warning = "⚠️",
    info = "ℹ️",
    debug = "🔍",
    system = "⚙️",
    opengl = "🎮",
    unknown = "❓"
}

local function get_colored_level(level, short_level)
    if level == "ERROR" or short_level == "ERR" then
        return colors.red .. short_level .. colors.reset
    elseif level == "WARN" or short_level == "WRN" then
        return colors.yellow .. short_level .. colors.reset
    elseif level == "INFO" or short_level == "INF" then
        return colors.green .. short_level .. colors.reset
    elseif level == "DEBUG" or short_level == "DBG" then
        return colors.blue .. short_level .. colors.reset
    else
        return colors.white .. short_level .. colors.reset
    end
end

local function get_emoji_for_line(line, level, component)
    -- Erros OpenGL
    if line:match("libEGL") or line:match("MESA:") or line:match("ZINK") or line:match("GL_") then
        return emojis.opengl
    -- Erros de sistema
    elseif level == "ERROR" or level == "ERR" then
        return emojis.error
    -- Warnings
    elseif level == "WARN" or level == "WRN" then
        return emojis.warning
    -- Info
    elseif level == "INFO" or level == "INF" then
        return emojis.info
    -- Debug
    elseif level == "DEBUG" or level == "DBG" then
        return emojis.debug
    -- Sistema
    elseif component == "SYSTEM" or component == "OPENGL" then
        return emojis.system
    else
        return emojis.unknown
    end
end

local function process_cero_line(line)
    if not line or line == "" then return nil end
    
    -- Padrão 1: Logs formatados do wezterm (HH:MM:SS.mmm  LEVEL  componente > mensagem)
    local timestamp, level, component, message = line:match("^(%d+:%d+:%d+%.%d+)%s+(%w+)%s+([%w_:]+)%s*%>%s*(.+)$")
    
    if timestamp and level and component and message then
        local clean_time = timestamp:match("^(%d+:%d+:%d+)")
        local short_level = level_map[level] or level:sub(1, 3)
        local short_component = component:gsub(".*:", ""):sub(1, 8):upper()
        local clean_message = message:gsub("%s+", " "):sub(1, 40)
        local colored_level = get_colored_level(level, short_level)
        local emoji = get_emoji_for_line(line, level, short_component)
        
        return string.format("%s %s %s %-8s %s", clean_time, emoji, colored_level, short_component, clean_message)
    end
    
    -- Padrão 2: Logs do sistema OpenGL (libEGL, MESA, etc)
    if line:match("^%s*libEGL") or line:match("^%s*MESA:") or line:match("^%s*EGL") or line:match("^%s*GL_") then
        local clean_message = line:gsub("%s+", " "):sub(1, 40)
        return string.format("%s %s %s %-8s %s", os.date("%H:%M:%S"), emojis.opengl, colors.cyan .. "SYS" .. colors.reset, "OPENGL", clean_message)
    end
    
    -- Padrão 3: Logs com timestamp mas sem formato padrão
    local timestamp, rest = line:match("^(%d+:%d+:%d+%.%d+)%s+(.+)$")
    if timestamp and rest then
        local clean_time = timestamp:match("^(%d+:%d+:%d+)")
        
        -- Tenta extrair nível da mensagem
        local level = "LOG"
        local short_level = "LOG"
        if rest:match("ERROR") or rest:match("error") then 
            level = "ERROR"
            short_level = "ERR"
        elseif rest:match("WARN") or rest:match("warning") then 
            level = "WARN"
            short_level = "WRN"
        elseif rest:match("INFO") or rest:match("info") then 
            level = "INFO"
            short_level = "INF"
        elseif rest:match("DEBUG") or rest:match("debug") then 
            level = "DEBUG"
            short_level = "DBG"
        end
        
        local clean_message = rest:gsub("%s+", " "):sub(1, 40)
        local colored_level = get_colored_level(level, short_level)
        local emoji = get_emoji_for_line(rest, level, "SYSTEM")
        
        return string.format("%s %s %s %-8s %s", clean_time, emoji, colored_level, "SYSTEM", clean_message)
    end
    
    -- Padrão 4: Captura ABSOLUTAMENTE TUDO o que não está vazio (último recurso)
    if line:match("%S") then
        local clean_message = line:gsub("%s+", " "):sub(1, 40)
        return string.format("%s %s %s %-8s %s", os.date("%H:%M:%S"), emojis.unknown, colors.white .. "LOG" .. colors.reset, "UNKNOWN", clean_message)
    end
    
    return nil
end

-- Processa arquivo com agrupamento e estilo
local home = os.getenv("HOME")
local raw_path = home .. "/wezterm.nix/main/wezterm/lua/logs.log"
local raw_file = io.open(raw_path, "r")

if not raw_file then
    print("CERO: logs.log não encontrado")
    return
end

local cero_path = home .. "/wezterm.nix/main/wezterm/logs.log"
local cero_file = io.open(cero_path, "w")

if not cero_file then
    print("CERO: erro ao criar arquivo")
    raw_file:close()
    return
end

-- Tabelas para agrupamento
local message_count = {}
local message_lines = {}

-- Processa cada linha - CAPTURA TUDO
local total_lines = 0
local processed_lines = 0
for line in raw_file:lines() do
    total_lines = total_lines + 1
    local cero = process_cero_line(line)
    if cero then
        processed_lines = processed_lines + 1
        if message_count[cero] then
            message_count[cero] = message_count[cero] + 1
        else
            message_count[cero] = 1
            message_lines[cero] = cero
        end
    end
end

-- Cabeçalho com estilo
cero_file:write(string.format("🎯 CERO %s %s\n", os.date("%Y-%m-%d"), os.date("%H:%M")))
cero_file:write(string.rep("✨", 30) .. "\n")

-- Estatística com cores
cero_file:write(string.format("-- %sProcessadas: %d/%d linhas (%.1f%%)%s\n", colors.cyan, processed_lines, total_lines, (processed_lines/total_lines)*100, colors.reset))

-- Imprime linhas únicas ou agrupadas com estilo
for key,value in pairs(message_count) do
    local line = message_lines[key]
    if value > 1 then
        cero_file:write(string.format("%s [x %d] 🔥%s\n", line, value, colors.reset))
    else
        cero_file:write(line .. "\n")
    end
end

-- Rodapé com estilo
cero_file:write(string.rep("✨", 30) .. "\n")
cero_file:write(string.format("🏁 CERO finalizado - %s linhas processadas\n", processed_lines))

raw_file:close()
cero_file:close()

print(string.format("🎉 CERO: processadas %d/%d linhas (%.1f%% com emojis e cores ANSI)", processed_lines, total_lines, (processed_lines/total_lines)*100))
