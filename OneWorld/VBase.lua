function onLoad()
    oneWorld = getObjectFromGUID(self.getGMNotes())
    sciptLinkPlate = [[
lh, pCol, sX, sY = nil, nil, nil, nil
function onDropped()
    local selfScale = self.getScale()
    sX, sY = math.ceil(selfScale.x*180), math.ceil(selfScale.z*180)
end
function onPickedUp()
    pCol = self.held_by_color
    if math.abs(Player[pCol].lift_height - 0.03) > 0.005 then
        lh = Player[pCol].lift_height
    end
    Player[pCol].lift_height = 0.03
end
local function returnLiftHeight()
    if pCol and lh then
        Player[pCol].lift_height = lh
        pCol, lh = nil, nil
    end
end
function onCollisionEnter() returnLiftHeight() end
function onDestroy() returnLiftHeight() end
]]
    CONFIG = JSON.encode({
        OBJECT_NAMES = {
            VBASE = "_OW_vBase",
            WBASE = "_OW_wBase",
            MBAG = "_OW_mBaG",
            ABAG = "_OW_aBaG"
        },
        BAG_NAMES = {
            DEFAULT = "Same_Name_Here",
        },
        NO_PACK_NAMES = { "Table", "Table_Custom" },
        ZONE_PREFIX = "SBx_",
        UI_COLORS = {
            YELLOW = {0.94, 0.75, 0.14},
            GRAY = {0.7, 0.7, 0.7},
            GREEN = {0.29, 0.62, 0.12}
        },
        POSITIONS = {
            VBASE_ENABLED_Y = 0.91,
            WBASE_OFFSET_Y = 0.11,
            WBASE_OFFSET_Z_FACTOR = 0.77
        },
        IMAGE_ASSETS = {
            DEFAULT_BASE = oneWorld.UI.getCustomAssets()[4].url,
            NEW_MAP_TOKEN = oneWorld.UI.getCustomAssets()[7].url,
            UI_LINK = oneWorld.UI.getCustomAssets()[6].url
        }
    })
end

function round(num)
    local mult = 10 ^ 2
    return math.ceil(num * mult) / mult
end

function parseStringInWords(data)
    local words = {}
    for word in data.pString:gmatch(data.rStr) do
        table.insert(words, word)
    end
    return words
end

function setObjectsInteractable(data)
    for _, obj in ipairs(data.objects) do
        if obj then
            obj.interactable = data.isInteractable
            if data.isLocked then
                obj.lock()
            else
                obj.unlock()
            end
        end
    end
end

function setNewLink(data)
    local plate = data.plateScale or {x = 4.5, z = 2.65}
    local w, h = 450/plate.x, 270/plate.z
    local lX, lZ = data.locP.x, data.locP.z
    local tScale = data.collisionObj.getScale()
    local sX = data.collisionObj.getVar("sX") or math.ceil(tScale.x*180)
    local sY = data.collisionObj.getVar("sY") or math.ceil(tScale.z*180)
    local x, y = round(lX*w), round(lZ*h)
    if(data.oneWorld.getVar("r90") == 1 and self.getRotation().z == 180) then
        x = x*(-1)
    end
    local lnk = data.oneWorld.getVar("lnk")
    lnk = lnk ~= nil and lnk ~= "" and lnk.."," or ""
    local newLnk = string.format("%s(%.2f;%.2f)(%.2f;%.2f)@%s", lnk, x, y, sX, sY, data.collisionObj.getDescription())
    data.oneWorld.setVar("lnk", newLnk)
end

function split(info)
    local result = {}
    for part in info.inputString:gmatch("[^"..info.separator.."]+") do
        table.insert(result, part)
    end
    return result
end

function SetUIText(text)
    local oneWorldUI, aBase, pxy, treeMap = oneWorld.UI, oneWorld.getVar("aBase"), oneWorld.getVar("pxy"), oneWorld.getVar("treeMap")
    local uiText = text ~= nil and text or "One World"
    oneWorldUI.setAttribute("mTxt", "text", uiText)
    local name = oneWorld.call("ParceData", treeMap[treeMap[0]])
    if not aBase or uiText == name then
        oneWorldUI.setAttribute("mTxt", "textColor", "White")
    elseif pxy then
        oneWorldUI.setAttribute("mTxt", "textColor", "Green")
    else
        oneWorldUI.setAttribute("mTxt", "textColor", "Grey")
    end
end