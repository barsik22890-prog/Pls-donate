-- PLS DONATE - ПРОФЕССИОНАЛЬНЫЙ СКРИПТ ДЛЯ ДОНАТОВ
-- Функции: меню с кнопкой открытия, установка суммы доната, авто-принятие

local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local runService = game:GetService("RunService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local userInputService = game:GetService("UserInputService")

-- НАСТРОЙКИ
local settings = {
    donationAmount = 100,  -- Сумма доната по умолчанию
    autoAccept = true,    -- Автоматически принимать донаты
    menuKey = Enum.KeyCode.R -- Клавиша открытия меню (R)
}

-- GUI (главное меню)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PlsDonateHub"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Основное меню
local mainMenu = Instance.new("Frame")
mainMenu.Name = "MainMenu"
mainMenu.Size = UDim2.new(0, 320, 0, 380)
mainMenu.Position = UDim2.new(0.5, -160, 0.5, -190)
mainMenu.BackgroundColor3 = Color3.fromRGB(20, 25, 40)
mainMenu.BackgroundTransparency = 0.1
mainMenu.BorderSizePixel = 2
mainMenu.BorderColor3 = Color3.fromRGB(255, 215, 0)
mainMenu.Visible = false -- Скрыто по умолчанию
mainMenu.Parent = screenGui

-- Заголовок
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 45)
titleBar.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
titleBar.BackgroundTransparency = 0.2
titleBar.Parent = mainMenu

local titleText = Instance.new("TextLabel")
titleText.Text = "💎 PLS DONATE HUB"
titleText.Size = UDim2.new(1, -50, 1, 0)
titleText.Position = UDim2.new(0, 10, 0, 0)
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.BackgroundTransparency = 1
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.TextScaled = true
titleText.Parent = titleBar

-- Кнопка закрытия (X)
local closeBtn = Instance.new("TextButton")
closeBtn.Text = "✕"
closeBtn.Size = UDim2.new(0, 35, 1, 0)
closeBtn.Position = UDim2.new(1, -40, 0, 0)
closeBtn.BackgroundTransparency = 1
closeBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
closeBtn.TextSize = 20
closeBtn.Parent = titleBar

closeBtn.MouseButton1Click:Connect(function()
    mainMenu.Visible = false
end)

-- Контейнер для кнопок
local container = Instance.new("ScrollingFrame")
container.Size = UDim2.new(1, -10, 1, -55)
container.Position = UDim2.new(0, 5, 0, 50)
container.BackgroundTransparency = 1
container.Parent = mainMenu

-- ФУНКЦИЯ СОЗДАНИЯ КНОПОК
local function createButton(text, yPos, color, callback)
    local btn = Instance.new("TextButton")
    btn.Text = text
    btn.Size = UDim2.new(1, -10, 0, 38)
    btn.Position = UDim2.new(0, 5, 0, yPos)
    btn.BackgroundColor3 = color or Color3.fromRGB(40, 50, 70)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.BorderSizePixel = 0
    btn.Parent = container
    
    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = btn.BackgroundColor3 + Color3.fromRGB(20, 20, 20)
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = color or Color3.fromRGB(40, 50, 70)
    end)
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function createToggle(text, yPos, defaultState, callback)
    local state = defaultState
    local btn = Instance.new("TextButton")
    btn.Text = text .. " [" .. (state and "ON" or "OFF") .. "]"
    btn.Size = UDim2.new(1, -10, 0, 38)
    btn.Position = UDim2.new(0, 5, 0, yPos)
    btn.BackgroundColor3 = state and Color3.fromRGB(30, 180, 30) or Color3.fromRGB(180, 30, 30)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.BorderSizePixel = 0
    btn.Parent = container
    
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = text .. " [" .. (state and "ON" or "OFF") .. "]"
        btn.BackgroundColor3 = state and Color3.fromRGB(30, 180, 30) or Color3.fromRGB(180, 30, 30)
        callback(state)
    end)
    return btn, state
end

-- СОЗДАНИЕ МЕНЮ
local yPos = 5

-- Заголовок "Донат"
local header1 = Instance.new("TextLabel")
header1.Text = "💰 НАСТРОЙКИ ДОНАТА"
header1.Size = UDim2.new(1, -10, 0, 25)
header1.Position = UDim2.new(0, 5, 0, yPos)
header1.TextColor3 = Color3.fromRGB(255, 215, 0)
header1.BackgroundTransparency = 1
header1.TextXAlignment = Enum.TextXAlignment.Left
header1.TextSize = 13
header1.Parent = container
yPos = yPos + 28

-- Кнопка суммы доната
local amountBtn = createButton("💎 Сумма доната: " .. settings.donationAmount .. " Robux", yPos, Color3.fromRGB(50, 80, 120), function()
    -- Создаём диалог ввода
    local dialog = Instance.new("TextBox")
    dialog.Size = UDim2.new(0, 200, 0, 40)
    dialog.Position = UDim2.new(0.5, -100, 0.5, -20)
    dialog.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    dialog.TextColor3 = Color3.fromRGB(255, 255, 255)
    dialog.Text = tostring(settings.donationAmount)
    dialog.PlaceholderText = "Введите сумму Robux"
    dialog.ClearTextOnFocus = false
    dialog.Parent = screenGui
    
    dialog.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local num = tonumber(dialog.Text)
            if num and num > 0 then
                settings.donationAmount = math.floor(num)
                amountBtn.Text = "💎 Сумма доната: " .. settings.donationAmount .. " Robux"
            end
        end
        dialog:Destroy()
    end)
    dialog:CaptureFocus()
end)
yPos = yPos + 42

-- Кнопка "Задонатить мне"
local donateBtn = createButton("💳 ЗАДОНАТИТЬ МНЕ " .. settings.donationAmount .. " Robux", yPos, Color3.fromRGB(255, 180, 0), function()
    sendDonateRequest(settings.donationAmount)
end)
yPos = yPos + 42

-- Кнопка быстрого доната (настраиваемая)
local quickAmounts = {50, 100, 200, 500, 1000}
for i, amount in ipairs(quickAmounts) do
    local btn = createButton("⚡ " .. amount .. " Robux", yPos, Color3.fromRGB(30, 60, 100), function()
        sendDonateRequest(amount)
    end)
    yPos = yPos + 38
end

-- Разделитель
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -10, 0, 2)
divider.Position = UDim2.new(0, 5, 0, yPos)
divider.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
divider.BackgroundTransparency = 0.5
divider.Parent = container
yPos = yPos + 10

-- Заголовок "Настройки"
local header2 = Instance.new("TextLabel")
header2.Text = "⚙️ НАСТРОЙКИ"
header2.Size = UDim2.new(1, -10, 0, 25)
header2.Position = UDim2.new(0, 5, 0, yPos)
header2.TextColor3 = Color3.fromRGB(255, 215, 0)
header2.BackgroundTransparency = 1
header2.TextXAlignment = Enum.TextXAlignment.Left
header2.TextSize = 13
header2.Parent = container
yPos = yPos + 28

-- Авто-принятие донатов
local autoToggle, autoState = createToggle("🔄 Авто-принятие донатов", yPos, settings.autoAccept, function(state)
    settings.autoAccept = state
end)
yPos = yPos + 42

-- Горячая клавиша
local keyBtn = createButton("⌨️ Клавиша меню: " .. tostring(settings.menuKey.Name), yPos, Color3.fromRGB(40, 40, 60), function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "⌨️ Нажмите клавишу",
        Text = "Нажмите любую клавишу для смены горячей клавиши",
        Duration = 3
    })
    
    local connection
    connection = userInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode then
            settings.menuKey = input.KeyCode
            keyBtn.Text = "⌨️ Клавиша меню: " .. tostring(settings.menuKey.Name)
            connection:Disconnect()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "✅ Клавиша изменена",
                Text = "Новая клавиша: " .. tostring(settings.menuKey.Name),
                Duration = 2
            })
        end
    end)
end)
yPos = yPos + 42

-- Обновление размера
container.CanvasSize = UDim2.new(0, 0, 0, yPos + 30)

-- ФУНКЦИЯ ОТПРАВКИ ДОНАТА
function sendDonateRequest(amount)
    -- Проверяем, находимся ли мы в игре Pls Donate
    if not game.PlaceId == 8737602449 then
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "❌ Ошибка",
            Text = "Вы должны быть в игре Pls Donate!",
            Duration = 3
        })
        return
    end
    
    -- Пытаемся найти удалённое событие для доната
    local remoteEvent = replicatedStorage:FindFirstChild("DonateRequest") or 
                        replicatedStorage:FindFirstChild("RequestDonation") or
                        replicatedStorage:FindFirstChild("RemoteEvent")
    
    if remoteEvent and remoteEvent:IsA("RemoteEvent") then
        -- Отправляем запрос на донат
        remoteEvent:FireServer(player.Name, amount)
        
        -- Уведомление об успехе
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "💳 Запрос отправлен!",
            Text = "Вы запросили " .. amount .. " Robux. Ожидайте!",
            Duration = 3
        })
        
        print("[PlsDonateHub] Запрос доната на " .. amount .. " Robux отправлен")
    else
        -- Альтернативный метод: поиск в Workspace
        local donatePart = workspace:FindFirstChild("DonateButton") or 
                           workspace:FindFirstChild("Donate") or
                           workspace:FindFirstChild(player.Name .. "_Donate")
        
        if donatePart then
            -- Имитация клика по кнопке доната
            local clickEvent = donatePart:FindFirstChild("ClickDetector")
            if clickEvent then
                clickEvent:FireClick(mouse)
            end
        else
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "❌ Ошибка",
                Text = "Не удалось найти систему донатов. Попробуйте позже.",
                Duration = 4
            })
        end
    end
end

-- АВТО-ПРИНЯТИЕ ДОНАТОВ
local function autoAcceptDonations()
    while task.wait(0.5) do
        if not settings.autoAccept then continue end
        
        -- Поиск кнопок принятия донатов
        for _, child in pairs(player.PlayerGui:GetDescendants()) do
            if child:IsA("TextButton") and child:IsVisible() then
                local text = child.Text or ""
                if text:lower():find("accept") or text:lower():find("принять") or text:find("✔") then
                    child:FireClick()
                end
            end
        end
        
        -- Поиск через службу игрока
        local donationGUI = player.PlayerGui:FindFirstChild("DonationGUI")
        if donationGUI then
            for _, btn in pairs(donationGUI:GetDescendants()) do
                if btn:IsA("TextButton") and btn.Visible and btn.Text and btn.Text:lower():find("accept") then
                    btn:FireClick()
                end
            end
        end
    end
end

-- ЗАПУСК АВТО-ПРИНЯТИЯ
task.spawn(autoAcceptDonations)

-- ОТКРЫТИЕ/ЗАКРЫТИЕ МЕНЮ ПО КНОПКЕ
userInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == settings.menuKey then
        mainMenu.Visible = not mainMenu.Visible
        
        -- Анимация появления
        if mainMenu.Visible then
            mainMenu.BackgroundTransparency = 0.5
            game:GetService("TweenService"):Create(mainMenu, 
                TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 
                {BackgroundTransparency = 0.1}
            ):Play()
        end
    end
end)

-- УВЕДОМЛЕНИЕ О ЗАГРУЗКЕ
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "💎 Pls Donate Hub",
    Text = "Нажмите R для открытия меню!",
    Duration = 5
})

print("[PlsDonateHub] Скрипт загружен! Нажмите R для меню")
