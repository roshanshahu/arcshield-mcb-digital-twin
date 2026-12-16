function SmartMCB_TestBench_App_v3
% SMARTMCB TESTBENCH APP V3
% Educational IEC 60898-1-oriented MCB short-circuit digital twin.
% Includes point-on-wave fault modelling, discrete R-L bank selection,
% B/C/D magnetic pickup, progressive interruption model, PASS/REVIEW/FAIL,
% automated digital scenarios and CSV/PNG export.
% This is NOT a certification tool and does not replace accredited tests.

fig = uifigure('Name','SmartMCB TestBench V3 | IEC-Oriented Digital Twin', ...
    'Position',[40 25 1540 920],'Color',[0.96 0.98 1.00]);

% Header
uipanel(fig,'Position',[0 863 1540 57],'BackgroundColor',[0.04 0.16 0.30], ...
    'BorderType','none');
uilabel(fig,'Text','SmartMCB TestBench V3', ...
    'Position',[25 878 390 30],'FontSize',24,'FontWeight','bold', ...
    'FontColor',[1 1 1]);
uilabel(fig,'Text','Automated MCB short-circuit pre-validation digital twin', ...
    'Position',[425 883 530 22],'FontSize',13,'FontColor',[0.70 0.90 1.00]);

% ---------------- Input panel ----------------
inPanel = uipanel(fig,'Title','TEST INPUTS & AUTOMATED SCENARIOS', ...
    'Position',[18 95 350 750],'FontWeight','bold','FontSize',14, ...
    'BackgroundColor',[1 1 1]);

uilabel(inPanel,'Text','Digital test scenario','Position',[18 690 165 22], ...
    'FontWeight','bold');
scenarioDrop = uidropdown(inPanel, ...
    'Items',{'Custom','500 A Scenario','1.5 kA Scenario','3 kA Scenario','6 kA Scenario','10 kA Scenario'}, ...
    'Value','500 A Scenario','Position',[185 690 145 24], ...
    'ValueChangedFcn',@(src,event) loadScenario());

uilabel(inPanel,'Text','Supply voltage, V RMS','Position',[18 645 175 22], ...
    'FontWeight','bold');
VField = uieditfield(inPanel,'numeric','Position',[215 645 105 24], ...
    'Value',230,'Limits',[1 440]);

uilabel(inPanel,'Text','Frequency, Hz','Position',[18 605 175 22], ...
    'FontWeight','bold');
fField = uieditfield(inPanel,'numeric','Position',[215 605 105 24], ...
    'Value',50,'Limits',[1 100]);

uilabel(inPanel,'Text','Target Icc, A RMS','Position',[18 565 175 22], ...
    'FontWeight','bold');
IccField = uieditfield(inPanel,'numeric','Position',[215 565 105 24], ...
    'Value',500,'Limits',[50 10000]);
IccSlider = uislider(inPanel,'Position',[25 542 285 3], ...
    'Limits',[50 10000],'Value',500, ...
    'MajorTicks',[50 500 1500 3000 6000 10000], ...
    'ValueChangedFcn',@(src,event) syncIccSlider());

uilabel(inPanel,'Text','Power factor, lagging','Position',[18 500 175 22], ...
    'FontWeight','bold');
PFField = uieditfield(inPanel,'numeric','Position',[215 500 105 24], ...
    'Value',0.95,'Limits',[0.20 1.00]);
PFSlider = uislider(inPanel,'Position',[25 477 285 3], ...
    'Limits',[0.20 1.00],'Value',0.95, ...
    'MajorTicks',[0.2 0.4 0.6 0.8 1.0], ...
    'ValueChangedFcn',@(src,event) syncPFSlider());

uilabel(inPanel,'Text','MCB rated current, In','Position',[18 435 175 22], ...
    'FontWeight','bold');
InField = uieditfield(inPanel,'numeric','Position',[215 435 105 24], ...
    'Value',16,'Limits',[0.5 63]);
InSlider = uislider(inPanel,'Position',[25 412 285 3], ...
    'Limits',[0.5 63],'Value',16, ...
    'MajorTicks',[1 6 10 16 20 32 63], ...
    'ValueChangedFcn',@(src,event) syncInSlider());

uilabel(inPanel,'Text','MCB curve','Position',[18 370 175 22], ...
    'FontWeight','bold');
curveDrop = uidropdown(inPanel,'Items',{'B','C','D'},'Value','C', ...
    'Position',[215 370 105 24]);

uilabel(inPanel,'Text','Fault angle, degrees','Position',[18 330 175 22], ...
    'FontWeight','bold');
angleField = uieditfield(inPanel,'numeric','Position',[215 330 105 24], ...
    'Value',0,'Limits',[0 180]);
angleSlider = uislider(inPanel,'Position',[25 307 285 3], ...
    'Limits',[0 180],'Value',0,'MajorTicks',[0 45 90 135 180], ...
    'ValueChangedFcn',@(src,event) syncAngleSlider());

uilabel(inPanel,'Text','Fault start time, s','Position',[18 265 175 22], ...
    'FontWeight','bold');
faultField = uieditfield(inPanel,'numeric','Position',[215 265 105 24], ...
    'Value',0.040,'Limits',[0.005 0.120]);

uilabel(inPanel,'Text','Magnetic delay, ms','Position',[18 225 175 22], ...
    'FontWeight','bold');
delayField = uieditfield(inPanel,'numeric','Position',[215 225 105 24], ...
    'Value',5,'Limits',[0 50]);

uilabel(inPanel,'Text','Interruption time, ms','Position',[18 185 175 22], ...
    'FontWeight','bold');
interruptField = uieditfield(inPanel,'numeric','Position',[215 185 105 24], ...
    'Value',1.5,'Limits',[0.1 10]);

runButton = uibutton(inPanel,'push','Text','RUN DIGITAL TWIN', ...
    'Position',[18 122 312 42],'FontSize',14,'FontWeight','bold', ...
    'BackgroundColor',[0.05 0.40 0.75],'FontColor',[1 1 1], ...
    'ButtonPushedFcn',@(src,event) runTest());

resetButton = uibutton(inPanel,'push','Text','Reset defaults', ...
    'Position',[18 77 150 32],'ButtonPushedFcn',@(src,event) resetInputs());
exportButton = uibutton(inPanel,'push','Text','Export CSV + PNG', ...
    'Position',[180 77 150 32],'FontWeight','bold', ...
    'ButtonPushedFcn',@(src,event) exportAll());

uilabel(inPanel,'Text',['Workflow: Validate inputs -> Calculate R-L -> Select bank -> ' ...
    'Apply fault -> Detect trip -> Open MCB -> Decide result.'], ...
    'Position',[18 18 312 48],'WordWrap','on','FontSize',10, ...
    'FontColor',[0.25 0.40 0.55]);

% ---------------- Result panels ----------------
calcPanel = uipanel(fig,'Title','IDEAL & DISCRETE R-L TEST CIRCUIT', ...
    'Position',[388 685 420 160],'FontWeight','bold','FontSize',14, ...
    'BackgroundColor',[1 1 1]);
calcText = uitextarea(calcPanel,'Position',[10 10 400 118],'Editable','off', ...
    'FontName','Consolas','FontSize',11,'Value',{'Run the model.'});

metricPanel = uipanel(fig,'Title','PERFORMANCE, VALIDATION & RESULT', ...
    'Position',[825 685 695 160],'FontWeight','bold','FontSize',14, ...
    'BackgroundColor',[1 1 1]);
metricText = uitextarea(metricPanel,'Position',[10 10 675 118],'Editable','off', ...
    'FontName','Consolas','FontSize',11,'Value',{'Run the model.'});

statusPanel = uipanel(fig,'Position',[388 642 1132 33], ...
    'BackgroundColor',[0.92 0.97 1.00],'BorderColor',[0.72 0.85 0.95]);
statusLabel = uilabel(statusPanel,'Text','Ready. Select a scenario and run the digital twin.', ...
    'Position',[12 5 1100 22],'FontWeight','bold','FontSize',12, ...
    'FontColor',[0.05 0.35 0.65]);

% ---------------- Plots ----------------
voltageAx = uiaxes(fig,'Position',[388 430 1132 185]);
title(voltageAx,'1. Source Voltage and Point-on-Wave Fault Application');
ylabel(voltageAx,'Voltage (V)'); grid(voltageAx,'on');

currentAx = uiaxes(fig,'Position',[388 240 1132 165]);
title(currentAx,'2. MCB Fault Current, Magnetic Pickup and Interruption');
ylabel(currentAx,'Current (A)'); grid(currentAx,'on');

stateAx = uiaxes(fig,'Position',[388 55 1132 155]);
title(stateAx,'3. Automated Test Sequence');
ylabel(stateAx,'State'); xlabel(stateAx,'Time (s)'); grid(stateAx,'on');

% Data shared with export callback.
last = struct();

% Keep numeric fields and sliders synchronized.
IccField.ValueChangedFcn = @(src,event) syncIccField();
PFField.ValueChangedFcn = @(src,event) syncPFField();
InField.ValueChangedFcn = @(src,event) syncInField();
angleField.ValueChangedFcn = @(src,event) syncAngleField();

loadScenario();

    function syncIccSlider
        IccField.Value = round(IccSlider.Value);
        scenarioDrop.Value = 'Custom';
    end
    function syncPFSlider
        PFField.Value = round(PFSlider.Value,3);
        scenarioDrop.Value = 'Custom';
    end
    function syncInSlider
        InField.Value = round(InSlider.Value,1);
        scenarioDrop.Value = 'Custom';
    end
    function syncAngleSlider
        angleField.Value = round(angleSlider.Value);
        scenarioDrop.Value = 'Custom';
    end
    function syncIccField
        IccSlider.Value = min(max(IccField.Value,50),10000);
        scenarioDrop.Value = 'Custom';
    end
    function syncPFField
        PFSlider.Value = min(max(PFField.Value,0.20),1.00);
        scenarioDrop.Value = 'Custom';
    end
    function syncInField
        InSlider.Value = min(max(InField.Value,0.5),63);
        scenarioDrop.Value = 'Custom';
    end
    function syncAngleField
        angleSlider.Value = min(max(angleField.Value,0),180);
        scenarioDrop.Value = 'Custom';
    end

    function loadScenario
        switch scenarioDrop.Value
            case '500 A Scenario'
                VField.Value=230; fField.Value=50; IccField.Value=500; PFField.Value=0.95;
                InField.Value=16; curveDrop.Value='C'; angleField.Value=0; faultField.Value=0.040;
                delayField.Value=5; interruptField.Value=1.5;
            case '1.5 kA Scenario'
                VField.Value=230; fField.Value=50; IccField.Value=1500; PFField.Value=0.85;
                InField.Value=16; curveDrop.Value='C'; angleField.Value=45; faultField.Value=0.040;
                delayField.Value=5; interruptField.Value=1.5;
            case '3 kA Scenario'
                VField.Value=230; fField.Value=50; IccField.Value=3000; PFField.Value=0.80;
                InField.Value=16; curveDrop.Value='C'; angleField.Value=90; faultField.Value=0.040;
                delayField.Value=4; interruptField.Value=1.0;
            case '6 kA Scenario'
                VField.Value=230; fField.Value=50; IccField.Value=6000; PFField.Value=0.70;
                InField.Value=16; curveDrop.Value='C'; angleField.Value=90; faultField.Value=0.040;
                delayField.Value=3; interruptField.Value=0.8;
            case '10 kA Scenario'
                VField.Value=230; fField.Value=50; IccField.Value=10000; PFField.Value=0.50;
                InField.Value=16; curveDrop.Value='D'; angleField.Value=90; faultField.Value=0.040;
                delayField.Value=2; interruptField.Value=0.6;
        end
        IccSlider.Value=IccField.Value; PFSlider.Value=PFField.Value;
        InSlider.Value=InField.Value; angleSlider.Value=angleField.Value;
        runTest();
    end

    function resetInputs
        scenarioDrop.Value='500 A Scenario';
        loadScenario();
    end

    function runTest
        V=VField.Value; f=fField.Value; targetIcc=IccField.Value; PF=PFField.Value;
        In=InField.Value; curve=curveDrop.Value; faultStart=faultField.Value;
        delay=delayField.Value*1e-3; interruptTime=interruptField.Value*1e-3;
        faultAngle=angleField.Value;

        if V<=0 || f<=0 || targetIcc<=0 || PF<=0 || PF>1 || faultStart<=0 || interruptTime<=0
            uialert(fig,'Use positive V, f, Icc, fault time and interruption time, with PF between 0 and 1.','Invalid input');
            return
        end

        % Ideal R-L values from target symmetrical RMS current and PF.
        Zideal=V/targetIcc;
        Rideal=Zideal*PF;
        XLideal=Zideal*sqrt(1-PF^2);
        Lideal=XLideal/(2*pi*f);

        % Practical selectable component-bank values.
        Rbank=[0.010 0.015 0.022 0.033 0.047 0.068 0.100 0.150 0.220 0.330 0.470 0.680 1.000 1.500 2.200];
        Lbank=[0.010 0.015 0.022 0.033 0.047 0.068 0.100 0.150 0.220 0.330 0.470 0.680 1.000 1.500 2.200 3.300 4.700 6.800 10.0]*1e-3;
        [Rerr,idxR]=min(abs(Rbank-Rideal));
        [Lerr,idxL]=min(abs(Lbank-Lideal));
        R=Rbank(idxR); L=Lbank(idxL);
        XL=2*pi*f*L;
        Z=sqrt(R^2+XL^2);
        estimatedIcc=V/Z;
        estimatedPF=R/Z;
        currentError=100*(estimatedIcc-targetIcc)/targetIcc;
        rError=100*(R-Rideal)/Rideal;
        lError=100*(L-Lideal)/Lideal;

        % Magnetic pickup threshold. Upper boundary used as conservative setting.
        switch curve
            case 'B'
                multiple=5;
                curveRange='3-5 x In';
            case 'C'
                multiple=10;
                curveRange='5-10 x In';
            case 'D'
                multiple=20;
                curveRange='10-20 x In';
        end
        Imag=multiple*In;

        % Point-on-wave consistency: source phase is selected such that
        % voltage at the instant of fault application equals Vm*sin(faultAngle).
        dt=2e-6;
        tEnd=max(faultStart+0.050,0.100);
        t=(0:dt:tEnd)';
        w=2*pi*f; Vm=sqrt(2)*V;
        sourcePhase=deg2rad(faultAngle)-w*faultStart;
        v=Vm*sin(w*t+sourcePhase);
        faultClosed=t>=faultStart;

        % Piecewise numerical model.
        % Before opening: L di/dt + R i = v.
        % During interruption: resistance ramps from R to Rfinal, giving
        % controlled current extinction instead of immediately forcing i=0.
        i=zeros(size(t));
        mcbClosed=true(size(t));
        detected=false; tripDetect=NaN; openTime=NaN; extinguishTime=NaN;
        Rfinal=max(1e4,10000*R);

        for k=2:numel(t)
            if ~faultClosed(k)
                continue
            end
            if ~detected
                Reff=R;
            elseif t(k)<openTime
                Reff=R;
            elseif t(k)<openTime+interruptTime
                alpha=(t(k)-openTime)/interruptTime;
                Reff=R+(Rfinal-R)*alpha;
                mcbClosed(k)=false;
            else
                mcbClosed(k)=false;
                i(k:end)=0;
                extinguishTime=t(k);
                break
            end
            i(k)=i(k-1)+dt*(v(k-1)-Reff*i(k-1))/L;
            if ~detected && abs(i(k))>=Imag
                detected=true;
                tripDetect=t(k);
                openTime=tripDetect+delay;
            end
        end

        if ~isnan(openTime) && isnan(extinguishTime)
            extinguishTime=min(openTime+interruptTime,t(end));
        end

        active=t>=faultStart & t<=min(faultStart+0.040,tEnd);
        if any(active)
            IrmsFault=sqrt(mean(i(active).^2));
            I2t=trapz(t(active),i(active).^2);
        else
            IrmsFault=0; I2t=0;
        end
        Ip=max(abs(i));
        targetErrorAbs=abs(currentError);

        % PASS / REVIEW / FAIL decision rules.
        inputPass=PF>=0.20 && PF<=1 && targetIcc>=50 && targetIcc<=10000;
        bankPass=targetErrorAbs<=10;
        bankReview=targetErrorAbs>10 && targetErrorAbs<=25;
        if ~inputPass
            result='FAIL'; resultColor=[0.75 0.10 0.10];
            reason='Invalid input range.';
        elseif ~detected
            result='FAIL'; resultColor=[0.75 0.10 0.10];
            reason='Magnetic pickup threshold not reached.';
        elseif ~isnan(extinguishTime) && bankPass
            result='PASS'; resultColor=[0.05 0.45 0.18];
            reason='Pickup and current interruption completed; current error <= 10%.';
        elseif ~isnan(extinguishTime) && bankReview
            result='REVIEW'; resultColor=[0.80 0.45 0.05];
            reason='Trip completed, but selected R-L bank current error is 10-25%.';
        else
            result='REVIEW'; resultColor=[0.80 0.45 0.05];
            reason='Review interruption timing or R-L bank selection.';
        end

        if detected
            workflow={'1. Inputs validated: COMPLETE'; ...
                '2. R-L circuit calculated: COMPLETE'; ...
                '3. Discrete R-L bank selected: COMPLETE'; ...
                '4. Fault applied: COMPLETE'; ...
                '5. Magnetic pickup: DETECTED'; ...
                '6. Magnetic delay timer: COMPLETE'; ...
                '7. MCB opening/current extinction: COMPLETE'; ...
                ['8. Final decision: ' result]};
        else
            workflow={'1. Inputs validated: COMPLETE'; ...
                '2. R-L circuit calculated: COMPLETE'; ...
                '3. Discrete R-L bank selected: COMPLETE'; ...
                '4. Fault applied: COMPLETE'; ...
                '5. Magnetic pickup: NOT DETECTED'; ...
                '6. Final decision: FAIL'};
        end

        calcText.Value={ ...
            sprintf('Ideal Z     = %.5f ohm',Zideal), ...
            sprintf('Ideal R     = %.5f ohm',Rideal), ...
            sprintf('Ideal X_L   = %.5f ohm',XLideal), ...
            sprintf('Ideal L     = %.4f mH',Lideal*1e3), ...
            ' ', ...
            sprintf('Selected R  = %.5f ohm (%+.1f%%)',R,rError), ...
            sprintf('Selected L  = %.4f mH (%+.1f%%)',L*1e3,lError), ...
            sprintf('Est. Icc    = %.1f A (%+.1f%%)',estimatedIcc,currentError), ...
            sprintf('Est. PF     = %.3f',estimatedPF)};

        if detected
            metricText.Value={ ...
                sprintf('MCB curve / pickup = %s / %.1f A (%s)',curve,Imag,curveRange), ...
                sprintf('Peak current Ip    = %.2f A',Ip), ...
                sprintf('Fault RMS current  = %.2f A',IrmsFault), ...
                sprintf('Let-through I^2t   = %.2f A^2s',I2t), ...
                sprintf('Trip detected      = %.6f s',tripDetect), ...
                sprintf('MCB opening        = %.6f s',openTime), ...
                sprintf('Current extinct    = %.6f s',extinguishTime), ...
                sprintf('RESULT: %s - %s',result,reason)};
        else
            metricText.Value={ ...
                sprintf('MCB curve / pickup = %s / %.1f A (%s)',curve,Imag,curveRange), ...
                sprintf('Peak current Ip    = %.2f A',Ip), ...
                sprintf('Fault RMS current  = %.2f A',IrmsFault), ...
                sprintf('Let-through I^2t   = %.2f A^2s',I2t), ...
                'Trip detected      = NOT DETECTED', ...
                'MCB opening        = NOT AVAILABLE', ...
                'Current extinct    = NOT AVAILABLE', ...
                sprintf('RESULT: %s - %s',result,reason)};
        end

        statusLabel.Text=sprintf('%s | %s',result,reason);
        statusLabel.FontColor=resultColor;

        % Voltage plot.
        cla(voltageAx);
        plot(voltageAx,t,v,'b','LineWidth',1.4); hold(voltageAx,'on');
        xline(voltageAx,faultStart,'--r','Fault applied','LabelVerticalAlignment','middle');
        if detected, xline(voltageAx,openTime,'--k','MCB opens','LabelVerticalAlignment','middle'); end
        xlim(voltageAx,[max(0,faultStart-0.010) min(tEnd,faultStart+0.035)]);
        grid(voltageAx,'on'); hold(voltageAx,'off');

        % Current plot.
        cla(currentAx);
        plot(currentAx,t,i,'r','LineWidth',1.6); hold(currentAx,'on');
        yline(currentAx,Imag,'--','Positive magnetic pickup','Color',[0.35 0.35 0.35]);
        yline(currentAx,-Imag,'--','Negative magnetic pickup','Color',[0.35 0.35 0.35]);
        xline(currentAx,faultStart,'--r','Fault applied','LabelVerticalAlignment','middle');
        if detected
            xline(currentAx,tripDetect,':','Pickup','Color',[0.9 0.45 0.0]);
            xline(currentAx,openTime,'--k','MCB opens','LabelVerticalAlignment','middle');
            xline(currentAx,extinguishTime,':','Current extinct','Color',[0.1 0.45 0.1]);
        end
        title(currentAx,sprintf('2. MCB Fault Current | Peak = %.2f A | %s',Ip,result));
        xlim(currentAx,[max(0,faultStart-0.010) min(tEnd,faultStart+0.035)]);
        grid(currentAx,'on'); hold(currentAx,'off');

        % Automated state sequence plot.
        cla(stateAx);
        faultState=double(faultClosed);
        plot(stateAx,t,faultState,'r','LineWidth',1.7); hold(stateAx,'on');
        plot(stateAx,t,double(mcbClosed),'k','LineWidth',1.7);
        xline(stateAx,faultStart,'--r','Fault command','LabelVerticalAlignment','middle');
        if detected, xline(stateAx,openTime,'--k','MCB opens','LabelVerticalAlignment','middle'); end
        yticks(stateAx,[0 1]); yticklabels(stateAx,{'0 = Open','1 = Closed'});
        ylim(stateAx,[-0.15 1.25]); xlim(stateAx,[max(0,faultStart-0.010) min(tEnd,faultStart+0.035)]);
        legend(stateAx,{'Fault switch closed','MCB closed'},'Location','eastoutside');
        grid(stateAx,'on'); hold(stateAx,'off');

        last=struct('t',t,'v',v,'i',i,'faultClosed',faultClosed, ...
            'mcbClosed',mcbClosed,'workflow',{workflow},'V',V,'f',f, ...
            'targetIcc',targetIcc,'PF',PF,'In',In,'curve',curve, ...
            'faultAngle',faultAngle,'faultStart',faultStart,'delay',delay, ...
            'interruptTime',interruptTime,'Zideal',Zideal,'Rideal',Rideal, ...
            'XLideal',XLideal,'Lideal',Lideal,'R',R,'L',L,'XL',XL, ...
            'estimatedIcc',estimatedIcc,'estimatedPF',estimatedPF, ...
            'currentError',currentError,'Imag',Imag,'Ip',Ip,'IrmsFault',IrmsFault, ...
            'I2t',I2t,'tripDetect',tripDetect,'openTime',openTime, ...
            'extinguishTime',extinguishTime,'result',result,'reason',reason);
    end

    function exportAll
        if isempty(fieldnames(last))
            uialert(fig,'Run the digital twin before exporting.','No test data');
            return
        end
        stamp=datestr(now,'yyyymmdd_HHMMSS');
        base=['SmartMCB_V3_' stamp];
        waveformTable=table(last.t,last.v,last.i,double(last.faultClosed),double(last.mcbClosed), ...
            'VariableNames',{'Time_s','Voltage_V','Current_A','FaultSwitchClosed','MCBClosed'});
        writetable(waveformTable,[base '_waveforms.csv']);

        summaryNames={'SupplyVoltage_V';'Frequency_Hz';'TargetIcc_A';'PowerFactor';'MCBRating_A'; ...
            'FaultAngle_deg';'FaultStart_s';'MagneticDelay_s';'InterruptionTime_s'; ...
            'IdealZ_ohm';'IdealR_ohm';'IdealXL_ohm';'IdealL_H';'SelectedR_ohm'; ...
            'SelectedL_H';'EstimatedIcc_A';'TargetCurrentError_percent';'MagneticPickup_A'; ...
            'PeakCurrent_A';'FaultRMS_A';'I2t_A2s';'TripDetection_s';'MCBOpening_s';'CurrentExtinction_s'};
        summaryValues=[last.V;last.f;last.targetIcc;last.PF;last.In;last.faultAngle; ...
            last.faultStart;last.delay;last.interruptTime;last.Zideal;last.Rideal;last.XLideal; ...
            last.Lideal;last.R;last.L;last.estimatedIcc;last.currentError;last.Imag;last.Ip; ...
            last.IrmsFault;last.I2t;last.tripDetect;last.openTime;last.extinguishTime];
        summaryTable=table(summaryNames,summaryValues,'VariableNames',{'Parameter','Value'});
        writetable(summaryTable,[base '_summary.csv']);

        exportgraphics(voltageAx,[base '_voltage.png'],'Resolution',200);
        exportgraphics(currentAx,[base '_current.png'],'Resolution',200);
        exportgraphics(stateAx,[base '_sequence.png'],'Resolution',200);

        workflowFile=fopen([base '_workflow.txt'],'w');
        fprintf(workflowFile,'SmartMCB TestBench V3 Digital Test Record\n');
        fprintf(workflowFile,'Result: %s\nReason: %s\n\n',last.result,last.reason);
        for q=1:numel(last.workflow), fprintf(workflowFile,'%s\n',last.workflow{q}); end
        fclose(workflowFile);

        uialert(fig,sprintf(['Export completed.\n\n%s_waveforms.csv\n%s_summary.csv\n' ...
            '%s_voltage.png\n%s_current.png\n%s_sequence.png\n%s_workflow.txt'], ...
            base,base,base,base,base,base),'Export complete');
    end
end
