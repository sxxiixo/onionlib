local onionlib = {}

onionlib.version = "luahole1.1-LuaAlpha"
onionlib.onionmath = {}
onionlib.onionkey = {}
local onionmath = onionlib.onionmath
local onionkey = onionlib.onionkey

onionmath.pi = math.pi

-- Verifiers
local function validate_number(n)
    if type(n) ~= "number" then
        error("Expected a number, got " .. type(n), 2)
    end
end

-- Note: busy-wait. os.time() has 1-second resolution, so fractional
-- delays are only accurate to the next whole second.
function onionlib.delay(seconds)
    validate_number(seconds)
    local target = os.time() + seconds
    while os.time() < target do end
end

-- onionkey (secure random hex)
local function is_windows()
    return package.config:sub(1, 1) == "\\"
end

local function hex_from_bytes(data)
    return (data:gsub(".", function(c)
        return string.format("%02x", c:byte())
    end))
end

local function urandom_hex(bytes)
    local f = io.open("/dev/urandom", "rb")
    if not f then return nil end
    local data = f:read(bytes)
    f:close()
    if not data or #data ~= bytes then return nil end
    return hex_from_bytes(data)
end

local function windows_hex(bytes)
    if not io.popen then return nil end
    local cmd = string.format(
        'powershell -NoProfile -NonInteractive -Command "' ..
        "$b=New-Object byte[] %d;" ..
        "[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b);" ..
        "($b|ForEach-Object{$_.ToString('x2')}) -join ''" ..
        '"', bytes)
    local p = io.popen(cmd)
    if not p then return nil end
    local out = p:read("*a")
    p:close()
    out = out and out:gsub("%s+", "")
    if out and #out == bytes * 2 and out:match("^%x+$") then
        return out
    end
    return nil
end

-- Returns a random hex string (bytes * 2 characters), or nil, errmsg.
-- Never silently falls back to math.random.
function onionkey.genrand(bytes)
    bytes = bytes or 16
    validate_number(bytes)
    if bytes < 1 or bytes % 1 ~= 0 then
        error("bytes must be a positive integer", 2)
    end
    local result
    if is_windows() then
        result = windows_hex(bytes)
    else
        result = urandom_hex(bytes)
    end
    if result then return result end
    return nil, "no secure random source available on this system"
end

-- onionmath
function onionmath.add(a, b)
    validate_number(a)
    validate_number(b)
    return a + b
end

function onionmath.subtract(a, b)
    validate_number(a)
    validate_number(b)
    return a - b
end

function onionmath.multiply(a, b)
    validate_number(a)
    validate_number(b)
    return a * b
end

function onionmath.divide(a, b)
    validate_number(a)
    validate_number(b)
    if b == 0 then
        error("Cannot divide by zero", 2)
    end
    return a / b
end

function onionmath.random_int(min, max)
    validate_number(min)
    validate_number(max)
    return math.random(min, max)
end

function onionmath.circle_area(radius)
    validate_number(radius)
    return onionmath.pi * (radius ^ 2)
end

print("Loaded OnionLib", onionlib.version)
return onionlib
