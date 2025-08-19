classdef FlightRouteApp < matlab.apps.AppBase
    % FlightRouteApp: Simple UI to plot flight routes between two points

    properties (Access = public)
        UIFigure          matlab.ui.Figure
        UIAxes            matlab.ui.control.UIAxes
        StartLatField     matlab.ui.control.NumericEditField
        StartLonField     matlab.ui.control.NumericEditField
        EndLatField       matlab.ui.control.NumericEditField
        EndLonField       matlab.ui.control.NumericEditField
        PlotButton        matlab.ui.control.Button
        LocateButton      matlab.ui.control.Button
        GyroLabel         matlab.ui.control.Label
    end

    properties (Access = private)
        MobileObj         % mobile device connection
    end

    methods (Access = private)
        function onPlotButtonPushed(app, ~)
            % Collect latitude and longitude values from input fields
            lat = [app.StartLatField.Value, app.EndLatField.Value];
            lon = [app.StartLonField.Value, app.EndLonField.Value];

            % Plot the route on the UIAxes
            geoplot(app.UIAxes, lat, lon, 'r-o', 'LineWidth', 2);
            geolimits(app.UIAxes, [min(lat) max(lat)], [min(lon) max(lon)]);
            grid(app.UIAxes, 'on');
        end

        function onLocateButtonPushed(app, ~)
            % Attempt to connect to mobile device and read sensors
            if isempty(app.MobileObj)
                if exist('mobiledev','class') == 8
                    app.MobileObj = mobiledev;
                    app.MobileObj.PositionSensorEnabled = 1;
                    app.MobileObj.OrientationSensorEnabled = 1;
                    start(app.MobileObj);
                else
                    uialert(app.UIFigure, '未检测到移动设备', '错误');
                    return;
                end
            end

            % Read current position
            [lat, lon] = app.MobileObj.Position;
            if ~isnan(lat) && ~isnan(lon)
                app.StartLatField.Value = lat;
                app.StartLonField.Value = lon;
            end

            % Read orientation (gyroscope)
            ori = app.MobileObj.Orientation;
            if all(~isnan(ori))
                app.GyroLabel.Text = sprintf('陀螺仪: %.2f %.2f %.2f', ori);
            end
        end
    end

    methods (Access = public)
        function app = FlightRouteApp
            % Create and configure components
            app.UIFigure = uifigure('Name', '航线绘制');
            app.UIAxes = geoaxes(app.UIFigure, 'Position', [25 120 350 220]);

            % Start latitude
            uilabel(app.UIFigure, 'Text', '起点纬度:', 'Position', [20 60 70 22]);
            app.StartLatField = uieditfield(app.UIFigure, 'numeric', 'Position', [90 60 80 22], 'Value', 0);

            % Start longitude
            uilabel(app.UIFigure, 'Text', '起点经度:', 'Position', [180 60 70 22]);
            app.StartLonField = uieditfield(app.UIFigure, 'numeric', 'Position', [250 60 80 22], 'Value', 0);

            % End latitude
            uilabel(app.UIFigure, 'Text', '终点纬度:', 'Position', [20 30 70 22]);
            app.EndLatField = uieditfield(app.UIFigure, 'numeric', 'Position', [90 30 80 22], 'Value', 10);

            % End longitude
            uilabel(app.UIFigure, 'Text', '终点经度:', 'Position', [180 30 70 22]);
            app.EndLonField = uieditfield(app.UIFigure, 'numeric', 'Position', [250 30 80 22], 'Value', 10);

            % Plot button
            app.PlotButton = uibutton(app.UIFigure, 'Text', '绘制航线', 'Position', [50 350 100 30], 'ButtonPushedFcn', @(btn,event) onPlotButtonPushed(app));

            % Locate button
            app.LocateButton = uibutton(app.UIFigure, 'Text', '定位', 'Position', [200 350 70 30], 'ButtonPushedFcn', @(btn,event) onLocateButtonPushed(app));

            % Gyroscope label
            app.GyroLabel = uilabel(app.UIFigure, 'Text', '陀螺仪: 未知', 'Position', [280 355 100 22]);
        end

        function delete(app)
            if ~isempty(app.MobileObj)
                stop(app.MobileObj);
            end
        end
    end
end

