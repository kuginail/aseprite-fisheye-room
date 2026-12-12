-- 魚眼っぽい部屋をつくるスクリプト
-- 勉強しながら作ったので余計なコメント多
-- 更新やサポートなどはありません


-- 現在のスプライトを取得
local sprite = app.sprite
if sprite == nil then
    app.alert("Please open a sprite.")
    return
end

if sprite.colorMode ~= ColorMode.RGB then
    app.alert("Please use RGB color mode.")
    return
end

local image = Image(sprite.width, sprite.height)

-- Vector3のような関数
local function Vector3(x, y, z)
    return {x = x, y = y, z = z}
end

-- vector3の各座標を線形補間する
local function lerp_vector3(v1, v2, t)
    local lerp_x = v1.x + (v2.x - v1.x)*t
    local lerp_y = v1.y + (v2.y - v1.y)*t
    local lerp_z = v1.z + (v2.z - v1.z)*t
    
    return Vector3(lerp_x, lerp_y, lerp_z)
end

-- 色を作成
local color = app.pixelColor.rgba(255, 0, 0, 255)

-- カメラの座標を定義
local camera_position = Vector3(8, 24, -32)
local camera_pitch = 30
local focal_length = 32
-- 歪曲の強さ
local distortion = 0.1

-- 2点間の直線を描画する
local function draw_line(x1, y1, x2, y2)
    local dx = x2 - x1
    local dy = y2 - y1
    local step_count = math.ceil(math.max(math.abs(dx), math.abs(dy)))

    -- 極端すぎると怖いので対策
    if step_count > 10000 then
        return
    end 

    if step_count ~= 0 then
        local step_x = dx / step_count
        local step_y = dy / step_count

        local current_x = x1
        local current_y = y1

        for i = 0, step_count do
            image:drawPixel(
                math.floor(current_x + 0.5),
                math.floor(current_y + 0.5),
                color
            )
            current_x = current_x + step_x
            current_y = current_y + step_y
        end
    else
        image:drawPixel(
            math.floor(x1 + 0.5),
            math.floor(y1 + 0.5),
            color
        )
    end
end

-- X軸を中心に座標を回転させる
local function rotate_x(v, angle)
    angle = math.rad(angle)
    local y = v.y*math.cos(angle) - v.z*math.sin(angle)
    local z =  v.y*math.sin(angle) + v.z*math.cos(angle)
    return Vector3(v.x, y, z)
end

-- ワールド座標をカメラ空間の座標に変換する
local function world_to_camera(v)
    local x = v.x - camera_position.x
    local y = v.y - camera_position.y
    local z = v.z - camera_position.z
    
    local rotate_v = rotate_x(Vector3(x,y,z), -camera_pitch)

    return rotate_v
end



-- 3次元座標を2次元座標に変換する
local function project(v)
    -- 歪曲が0の場合、z座標が極端に小さいと投影座標が巨大になり
    -- 描画処理が長時間停止する可能性があるので簡易的な対策として0.1に
    if v.z <= 0.1 then
        return nil, nil
    end

    -- 投影座標を計算
    local p_u = v.x / v.z
    local p_v = v.y / v.z

    -- 中央からの距離の二乗を計算
    local p_r_2 = p_u*p_u + p_v*p_v

    -- 歪曲倍率を計算
    local distortion_ratio = 1 / math.sqrt(1 + distortion * p_r_2)

    -- 歪曲を反映して投影
    local screen_x = p_u * distortion_ratio * focal_length
    local screen_y = -p_v * distortion_ratio * focal_length
    return screen_x, screen_y
end

-- 3Dの2点を投影して線を描く
local function draw_projected_line(v1, v2)
    -- 分割数
    local segments = 16

    -- 座標の保存
    local prev_x = nil
    local prev_y = nil

    -- 中央寄せオフセット
    local offset_x = sprite.width / 2
    local offset_y = sprite.height / 2

    for i = 0, segments do
        local t = i / segments
        
        -- 3dの2点を線形補間
        local lerp_point = lerp_vector3(v1, v2, t)

        local cv = world_to_camera(lerp_point)
        local x, y = project(cv)

        if x ~= nil and y ~= nil then
            x = x + offset_x
            y = y + offset_y

            if prev_x ~= nil and prev_y ~= nil then
                draw_line(prev_x, prev_y, x, y)
            end

            prev_x = x
            prev_y = y
        else
            prev_x = nil
            prev_y = nil
        end
    end
end

-- 床のグリッドを描画
local function draw_floor_grid(width, depth, spacing)
    -- 縦軸を描画
    for i = spacing, width-1, spacing do
        local point_a = Vector3(i,0, 0)
        local point_b = Vector3(i, 0, depth)

        draw_projected_line(point_a, point_b)
    end
    -- 横軸を描画
    for i = spacing, depth-1, spacing do
        local point_a = Vector3(0, 0, i)
        local point_b = Vector3(width, 0, i)

        draw_projected_line(point_a, point_b)
    end
end

-- 側面のグリッドを描画
local function draw_side_grid(x, height, depth, spacing)
    -- 縦線
    for i = spacing, depth - 1, spacing do
        draw_projected_line(
            Vector3(x, 0, i),
            Vector3(x, height, i)
        )
    end

    -- 横線
    for i = spacing, height - 1, spacing do
        draw_projected_line(
            Vector3(x, i, 0),
            Vector3(x, i, depth)
        )
    end
end

-- 奥壁のグリッドを描画
local function draw_back_grid(width, height, depth, spacing)
    -- 縦線
    for i = spacing, width - 1, spacing do
        draw_projected_line(
            Vector3(i, 0, depth),
            Vector3(i, height, depth)
        )
    end

    -- 横線
    for i = spacing, height - 1, spacing do
        draw_projected_line(
            Vector3(0, i, depth),
            Vector3(width, i, depth)
        )
    end
end

local function draw_box(width, height, depth)
    -- 頂点定義
    local point_a = Vector3(0, 0, 0)
    local point_b = Vector3(width, 0, 0)
    local point_c = Vector3(width, 0, depth)
    local point_d = Vector3(0, 0, depth)
    local point_e = Vector3(0, height, 0)
    local point_f = Vector3(width, height, 0)
    local point_g = Vector3(width, height, depth)
    local point_h = Vector3(0, height, depth)

    -- 前面
    draw_projected_line(point_a, point_b)
    draw_projected_line(point_a, point_e)
    draw_projected_line(point_e, point_f)
    draw_projected_line(point_f, point_b)

    -- 上面
    draw_projected_line(point_e, point_h)
    draw_projected_line(point_f, point_g)
    draw_projected_line(point_h, point_g)

    -- 下面
    draw_projected_line(point_a, point_d)
    draw_projected_line(point_b, point_c)
    draw_projected_line(point_d, point_c)

    -- 奥側の縦線
    draw_projected_line(point_g, point_c)
    draw_projected_line(point_h, point_d)
end

-- プレビューの管理
local preview_layer = nil
local preview_cel = nil
local target_frame = app.frame
local confirmed = false

local dlg = Dialog("Fisheye Room Generator")



-- 図形設定
dlg:separator{
    text = "Box Settings"
}

dlg:number{
    id = "width",
    label = "Width",
    text = "32",
    decimals = 0
}

dlg:number{
    id = "height",
    label = "Height",
    text = "96",
    decimals = 0
}

dlg:number{
    id = "depth",
    label = "Depth",
    text = "32",
    decimals = 0
}

-- カメラ設定
dlg:separator{
    text = "Camera Settings"
}

dlg:number{
    id = "camera_x",
    label = "X Position",
    text = "0",
    decimals = 1
}

dlg:number{
    id = "camera_y",
    label = "Y Position",
    text = "180",
    decimals = 1
}

dlg:number{
    id = "camera_z",
    label = "Z Position",
    text = "-120",
    decimals = 1
}

dlg:number{
    id = "camera_pitch",
    label = "Pitch (deg)",
    text = "45",
    decimals = 1
}

dlg:number{
    id = "focal_length",
    label = "Focal Length",
    text = "256",
    decimals = 1
}

-- 描画設定
dlg:separator{
    text = "Drawing Settings"
}

dlg:color{
    id = "line_color",
    label = "Line Color",
    color = Color{r = 255, g = 0, b = 0, a = 255}
}

dlg:number{
    id = "distortion",
    label = "Distortion Strength",
    text = "0.0",
    decimals = 1
}

dlg:separator{
    text = "Grid Settings"
}

dlg:check{
    id = "show_floor_grid",
    label = "Show Grid On",
    text = "Floor",
    selected = true
}

dlg:check{
    id = "show_back_grid",
    text = "Back Wall",
    selected = false
}

dlg:check{
    id = "show_left_grid",
    text = "Left Wall",
    selected = false
}

dlg:check{
    id = "show_right_grid",
    text = "Right Wall",
    selected = false
}

dlg:number{
    id = "grid_spacing",
    label = "Grid Spacing",
    text = "16",
    decimals = 0
}

dlg:color{
    id = "grid_color",
    label = "Grid Color",
    color = Color{r = 0, g = 0, b = 255, a = 60}
}


-- プレビューを更新する
local function update_preview()
    local data = dlg.data
    
    -- 入力値の確認
    if data.width > 4096 or
    data.height > 4096 or
    data.depth > 4096 then

        app.alert("Width, height, and depth must be 4096 or less.")
        return false
    end

    if data.width <= 0 or
    data.height <= 0 or
    data.depth <= 0 then
        app.alert("Width, height, and depth must be at least 1.")
        return false
    end

    if data.focal_length <= 0 then
        app.alert("Focal length must be greater than 0.")
        return false
    end

    if data.distortion < 0 then
        app.alert("Distortion strength must be 0 or greater.")
        return false
    end
        
    if data.grid_spacing <= 0 then
        app.alert("Grid spacing must be at least 1.")
        return false
    end
    

    -- カメラ設定
    camera_position = Vector3(
        data.width / 2 + data.camera_x,
        data.camera_y,
        data.camera_z
    )

    camera_pitch = data.camera_pitch
    focal_length = data.focal_length
    distortion = data.distortion

    -- 画像データを新しく作成
    image = Image(sprite.width, sprite.height)


    -- グリッド用の色に変更
    color = app.pixelColor.rgba(
        data.grid_color.red,
        data.grid_color.green,
        data.grid_color.blue,
        data.grid_color.alpha
    )


    -- グリッドの描画
    if data.show_floor_grid then
        draw_floor_grid(data.width, data.depth, data.grid_spacing)
    end

    -- 奥壁
    if data.show_back_grid then
        draw_back_grid(data.width, data.height, data.depth, data.grid_spacing)
    end

    -- 左壁
    if data.show_left_grid then
        draw_side_grid(0, data.height, data.depth, data.grid_spacing)
    end

    -- 右壁
    if data.show_right_grid then
        draw_side_grid(data.width, data.height, data.depth, data.grid_spacing)
    end


    -- 描画色に変更
    color = app.pixelColor.rgba(
        data.line_color.red,
        data.line_color.green,
        data.line_color.blue,
        data.line_color.alpha
    )

    -- 描画
    draw_box(data.width, data.height, data.depth)


    if preview_layer == nil then
        -- 初回のみレイヤーを生成
        preview_layer = sprite:newLayer()
        preview_layer.name = "Box Preview"

        preview_cel = sprite:newCel(
            preview_layer,
            target_frame,
            image,
            Point(0, 0)
        )
    else
        -- 既存のセルの画像を置き換える
        preview_cel.image = image
        preview_cel.position = Point(0, 0)
    end

    app.refresh()

    return true
end



-- プレビューボタン
dlg:button{
    id = "preview",
    text = "Preview",
    onclick = function()
        update_preview()
    end
}

-- 確定ボタン
dlg:button{
    id = "confirm",
    text = "Confirm",
    onclick = function()
        if update_preview() then
            preview_layer.name = "Box Frame"
            confirmed = true
            dlg:close()
        end
    end
}

-- キャンセルボタン
dlg:button{
    id = "cancel",
    text = "Cancel",
    onclick = function()
        dlg:close()
    end
}

-- ダイアログを表示
dlg:show()

-- 確定せずに閉じた場合
if not confirmed and preview_layer ~= nil then
    sprite:deleteLayer(preview_layer)
    app.refresh()
end
