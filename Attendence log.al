page 50115 "Attendance Log Page"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    Caption = 'Attendance Log';
    SourceTable = " Matrix Time Entry Record";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry Date"; Rec."Entry Date")
                {
                    ApplicationArea = All;
                    Caption = 'Date';
                    Style = Strong;
                }
                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                    Caption = 'User ID';

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        UserRec: Record "User";
                    begin
                        if Page.RunModal(Page::"User Lookup", UserRec) = Action::LookupOK then begin
                            Text := UserRec."User Name";
                            exit(true);
                        end;
                        exit(false);
                    end;
                }
                field("Clock In Time"; Rec."Clock In Time")
                {
                    ApplicationArea = All;
                    Caption = 'Clock In';
                }
                field("Clock Out Time"; Rec."Clock Out Time")
                {
                    ApplicationArea = All;
                    Caption = 'Clock Out';
                }
                field("Effective Hours"; Rec."Effective Hours")
                {
                    ApplicationArea = All;
                    Caption = 'Hours';
                    StyleExpr = HoursStyleVar;
                }
                field("Arrival"; Rec."Arrival")
                {
                    ApplicationArea = All;
                    Caption = 'Arrival Status';
                    StyleExpr = ArrivalStyleVar;
                }
            }
        }

    }

    actions
    {
        area(Processing)
        {
            action(FilterThisMonth)
            {
                Caption = 'This Month';
                ApplicationArea = All;
                Image = Period;
                trigger OnAction()
                var
                    StartDate: Date;
                    EndDate: Date;
                begin
                    StartDate := DMY2Date(1, Date2DMY(Today, 2), Date2DMY(Today, 3));
                    EndDate := CalcDate('<CM>', StartDate);
                    Rec.SetRange("Entry Date", StartDate, EndDate);
                    CurrPage.Update(false);
                end;
            }
            action(FilterLastMonth)
            {
                Caption = 'Last Month';
                ApplicationArea = All;
                Image = DateRange;
                trigger OnAction()
                var
                    StartDate: Date;
                    EndDate: Date;
                begin
                    StartDate := CalcDate('<-1M>',
                        DMY2Date(1, Date2DMY(Today, 2), Date2DMY(Today, 3)));
                    EndDate := CalcDate('<CM>', StartDate);
                    Rec.SetRange("Entry Date", StartDate, EndDate);
                    CurrPage.Update(false);
                end;
            }
            action(FilterToday)
            {
                Caption = 'Today';
                ApplicationArea = All;
                Image = DateRange;
                trigger OnAction()
                begin
                    Rec.SetRange("Entry Date", Today);
                    CurrPage.Update(false);
                end;
            }
            action(FilterOnTime)
            {
                Caption = 'On Time Only';
                ApplicationArea = All;
                Image = Approve;
                trigger OnAction()
                begin
                    Rec.SetRange("Arrival", 'On Time');
                    CurrPage.Update(false);
                end;
            }
            action(FilterLate)
            {
                Caption = 'Late Only';
                ApplicationArea = All;
                Image = Warning;
                trigger OnAction()
                begin
                    Rec.SetFilter("Arrival", '<>%1&<>%2', 'On Time', '');
                    CurrPage.Update(false);
                end;
            }
            action(ClearFilters)
            {
                Caption = 'Clear Filters';
                ApplicationArea = All;
                Image = ClearFilter;
                trigger OnAction()
                begin
                    Rec.SetRange("Entry Date");
                    Rec.SetRange("Arrival");
                    Rec.SetRange("User ID");
                    Rec.SetRange(Status);
                    CurrPage.Update(false);
                end;
            }
            action(ExportToExcel)
            {
                Caption = 'Export to Excel';
                ApplicationArea = All;
                Image = ExportToExcel;
                trigger OnAction()
                begin
                    ExportToExcelProc();
                end;
            }
        }

        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = '';

                actionref(Today_Ref; FilterToday) { }
                actionref(ThisMonth_Ref; FilterThisMonth) { }
                actionref(LastMonth_Ref; FilterLastMonth) { }
                actionref(OnTime_Ref; FilterOnTime) { }
                actionref(Late_Ref; FilterLate) { }
                actionref(Clear_Ref; ClearFilters) { }
                actionref(Export_Ref; ExportToExcel) { }
            }
        }
    }

    var
        HoursStyleVar: Text;
        ArrivalStyleVar: Text;

    trigger OnAfterGetRecord()
    begin
        if Rec."Effective Hours" >= 8 then
            HoursStyleVar := 'Favorable'
        else
            if Rec."Effective Hours" >= 4 then
                HoursStyleVar := 'Ambiguous'
            else
                HoursStyleVar := 'Unfavorable';

        if Rec."Arrival" = 'On Time' then
            ArrivalStyleVar := 'Favorable'
        else
            if Rec."Arrival" = '' then
                ArrivalStyleVar := 'Standard'
            else
                ArrivalStyleVar := 'Unfavorable';
    end;

    local procedure ExportToExcelProc()
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        FileNameTxt: Text;
    begin
        TempExcelBuffer.DeleteAll();

        // ── HEADER ROW ──
        TempExcelBuffer.NewRow();
        TempExcelBuffer.AddColumn('Date', false, '', true, false, false, '',
            TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('User ID', false, '', true, false, false, '',
            TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Clock In', false, '', true, false, false, '',
            TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Clock Out', false, '', true, false, false, '',
            TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Effective Hours', false, '', true, false, false, '',
            TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Arrival Status', false, '', true, false, false, '',
            TempExcelBuffer."Cell Type"::Text);

        // ── DATA ROWS ──
        if Rec.FindSet() then
            repeat
                TempExcelBuffer.NewRow();
                TempExcelBuffer.AddColumn(
                    Format(Rec."Entry Date"), false, '', false, false, false, '',
                    TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(
                    Rec."User ID", false, '', false, false, false, '',
                    TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(
                    Format(Rec."Clock In Time"), false, '', false, false, false, '',
                    TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(
                    Format(Rec."Clock Out Time"), false, '', false, false, false, '',
                    TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(
                    Rec."Effective Hours", false, '', false, false, false, '',
                    TempExcelBuffer."Cell Type"::Number);
                TempExcelBuffer.AddColumn(
                    Rec."Arrival", false, '', false, false, false, '',
                    TempExcelBuffer."Cell Type"::Text);
            until Rec.Next() = 0;

        // ── EXPORT ──
        FileNameTxt := 'Attendance_Log_' +
            Format(Today, 0, '<Year4><Month,2><Day,2>');
        TempExcelBuffer.CreateNewBook('Attendance Log');
        TempExcelBuffer.WriteSheet('Attendance', CompanyName, UserId());
        TempExcelBuffer.CloseBook();
        TempExcelBuffer.SetFriendlyFilename(FileNameTxt);
        TempExcelBuffer.OpenExcel();
    end;
}