classdef ImageProcessor < matlab.apps.AppBase
    properties (Access = public)
        % UI 组件
        UIFigure            matlab.ui.Figure
        ImageAxes           matlab.ui.control.UIAxes
        LoadButton          matlab.ui.control.Button
        PointSelectButton   matlab.ui.control.StateButton
        RegionSelectButton  matlab.ui.control.StateButton
        CoordDisplay        matlab.ui.control.TextArea
        
        % 数据属性
        currentImage        uint8
        selectionMode       char
        lastCoordinates     struct
        currentFolder       char
    end

    methods (Access = private)
        function loadFirstImage(app)
            % 选择文件夹对话框
            folder = uigetdir('', 'Select TIFF Folder');
            if isequal(folder, 0)
                return;
            end
            
            % 获取所有TIFF文件
            tifFiles = dir(fullfile(folder, '*.tif'));
            tifFiles = tifFiles(~[tifFiles.isdir]);  % 排除子目录
            
            % 验证文件存在性
            if isempty(tifFiles)
                errordlg('No TIFF files found in the selected folder', 'File Error');
                return;
            end
            
            % 按文件名排序
            [~, idx] = sort({tifFiles.name});
            firstFile = tifFiles(idx(1)).name;
            app.currentFolder = folder;
            
            % 读取并显示图像
            try
                app.currentImage = imread(fullfile(folder, firstFile));
                imshow(app.currentImage, 'Parent', app.ImageAxes);
                axis(app.ImageAxes, 'image');
                hold(app.ImageAxes, 'off');
                app.lastCoordinates = struct();  % 清除之前的坐标
                app.CoordDisplay.Value = '';     % 清空坐标显示
            catch ME
                errordlg(['Failed to load image: ' ME.message], 'Read Error');
            end
        end

        function onAxesClick(app, ~, ~)
            if isempty(app.currentImage)
                return;
            end
            
            cp = get(app.ImageAxes, 'CurrentPoint');
            x = round(cp(1,1));
            y = size(app.currentImage,1) - round(cp(1,2)) + 1;  % 修正Y坐标方向
            
            switch app.selectionMode
                case 'point'
                    app.lastCoordinates.point = [x, y];
                    hold(app.ImageAxes, 'on');
                    plot(app.ImageAxes, x, cp(1,2), 'r+', 'MarkerSize', 15);
                    hold(app.ImageAxes, 'off');
                    
                case 'region'
                    if ~isfield(app.lastCoordinates, 'regionStart')
                        app.lastCoordinates.regionStart = [x, y];
                        hold(app.ImageAxes, 'on');
                        app.lastCoordinates.regionPlot = plot(app.ImageAxes,...
                            cp(1,1), cp(1,2), 'rs', 'MarkerSize', 10);
                        hold(app.ImageAxes, 'off');
                    else
                        app.lastCoordinates.regionEnd = [x, y];
                        delete(app.lastCoordinates.regionPlot);
                        xCoords = sort([app.lastCoordinates.regionStart(1), x]);
                        yCoords = sort([app.lastCoordinates.regionStart(2), y]);
                        rectangle('Position',...
                            [xCoords(1), cp(1,2)-(yCoords(2)-yCoords(1)),...
                            xCoords(2)-xCoords(1), yCoords(2)-yCoords(1)],...
                            'EdgeColor', 'r', 'Parent', app.ImageAxes);
                        app.lastCoordinates.regionRect = [xCoords, yCoords];
                        app.selectionMode = 'none';
                    end
            end
            app.updateCoordDisplay();
        end

        function updateCoordDisplay(app)
            text = '';
            if isfield(app.lastCoordinates, 'point')
                text = sprintf('%sPoint: [%d, %d]\n', text,...
                    app.lastCoordinates.point(1),...
                    app.lastCoordinates.point(2));
            end
            if isfield(app.lastCoordinates, 'regionRect')
                rect = app.lastCoordinates.regionRect;
                text = sprintf('%sRegion: X[%d-%d], Y[%d-%d]\n', text,...
                    rect(1), rect(2), rect(3), rect(4));
            end
            app.CoordDisplay.Value = text;
        end
    end

    methods (Access = private)
        function createComponents(app)
            % 主窗口设置
            app.UIFigure = uifigure('Name', 'TIFF Processor');
            app.UIFigure.Position = [100 100 800 600];
            
            % 图像显示区域
            app.ImageAxes = uiaxes(app.UIFigure);
            app.ImageAxes.Position = [50 150 500 400];
            axis(app.ImageAxes, 'image');
            
            % 加载按钮
            app.LoadButton = uibutton(app.UIFigure, 'push',...
                'Text', 'Load TIFF Folder',...
                'Position', [50 50 150 30],...
                'ButtonPushedFcn', @(~,~) app.loadFirstImage());
            
            % 点选择按钮（状态按钮）
            app.PointSelectButton = uibutton(app.UIFigure, 'state',...
                'Text', 'Single Point',...
                'Position', [250 50 100 30],...
                'ValueChangedFcn', @(src,event) app.setMode(src, 'point'));
            
            % 区域选择按钮（状态按钮）
            app.RegionSelectButton = uibutton(app.UIFigure, 'state',...
                'Text', 'Region Select',...
                'Position', [400 50 100 30],...
                'ValueChangedFcn', @(src,event) app.setMode(src, 'region'));
            
            % 坐标显示区域
            app.CoordDisplay = uitextarea(app.UIFigure,...
                'Position', [600 150 150 400],...
                'Editable', 'off');
        end

        function setMode(app, src, mode)
            if src.Value
                app.selectionMode = mode;
                app.lastCoordinates = struct();
                cla(app.ImageAxes);
                imshow(app.currentImage, 'Parent', app.ImageAxes);
                set([app.PointSelectButton, app.RegionSelectButton], 'Value', false);
                src.Value = true;
            else
                app.selectionMode = 'none';
            end
        end
    end

    methods (Access = public)
        function app = ImageProcessor
            % 初始化组件
            app.createComponents();
            
            % 设置坐标轴点击回调
            set(app.ImageAxes, 'ButtonDownFcn', @app.onAxesClick);
            
            % 初始化属性
            app.selectionMode = 'none';
            app.lastCoordinates = struct();
            app.currentFolder = '';
            
            % 跨平台字体设置
            if ismac
                fontSize = 14;
            else
                fontSize = 12;
            end
            set(findall(app.UIFigure, '-property', 'FontSize'),...
                'FontSize', fontSize);
        end
    end
end