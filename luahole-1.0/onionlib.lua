local onionlib = {}

onionlib.version = "luahole1.0-LuaAlpha"
onionlib.onionmath = {}
onionlib.onionkey = {}
local onionmath = onionlib.onionmath
local onionkey = onionlib.onionkey

onionmath.pi = 3.14159

-- Verifiers
local function validate_number(n)
    if type(n) ~= "number" then
        error("Expected a number, got " .. type(n), 2)
    end
end

function onionlib.delay(seconds)
    validate_number(seconds)
    local start = os.clock()
    while os.clock() - start < seconds do

    end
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

        -- onionkey
function onionkey.genrand()
    local a = onionmath.random_int(1, 1000)
    local b = onionmath.random_int(100, 1000)
    local c = onionmath.random_int(200, 1000)
    local d = onionmath.random_int(300, 1000)
    local e = a + b + c + d * 10
    return e
end

print("Loaded OnionLib", onionlib.version)
return onionlib
