page 50114 "Employee Attendance Log"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = Lists;
    Caption = 'Attendance Log';
    SourceTable = " Matrix Time Entry Record";
    Editable = false;

    layout
    {
        area(Content)
        {
            // ── FILTER GROUP ──
            group(Filters)
            {
                Caption = 'Filter Options';
                ShowCaption = true;

                field(FilterFromDate; FilterFromDateVar)
                {
                    ApplicationArea = All;
                    Caption = 'From Date';
                    trigger OnValidate()
                    begin
                        ApplyFiltersProc();
                    end;
                }
                field(FilterToDate; FilterToDateVar)
                {
                    ApplicationArea = All;
                    Caption = 'To Date';
                    trigger OnValidate()
                    begin
                        ApplyFiltersProc();
                    end;
                }
                field(FilterStatus; FilterStatusVar)
                {
                    ApplicationArea = All;
                    Caption = 'Status Filter';

                    trigger OnValidate()
                    begin
                        ApplyFiltersProc();
                    end;
                }
            }

            // ── ATTENDANCE RECORDS ──
            repeater(Group)
            {
                field("Entry Date"; Rec."Entry Date")
                {
                    ApplicationArea = All;
                    Caption = 'Date';
                    Style = Strong;
                }
                field("Clock In Time"; Rec."Clock In Time")
                {
                    ApplicationArea = All;
                    Caption = 'Clock In';
                }
                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                    Caption = 'User ID';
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
            action(ApplyFilter)
            {
                Caption = 'Apply Filter';
                ApplicationArea = All;
                Image = Filter;
                trigger OnAction()
                begin
                    ApplyFiltersProc();
                end;
            }
            action(ClearFilter)
            {
                Caption = 'Clear Filter';
                ApplicationArea = All;
                Image = ClearFilter;
                trigger OnAction()
                begin
                    ClearFiltersProc();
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
    }

    var
        FilterFromDateVar: Date;
        FilterToDateVar: Date;
        FilterStatusVar: Option " ",Open,Closed;
        HoursStyleVar: Text;
        ArrivalStyleVar: Text;
        CurrentUserFilter: Code[50];

    trigger OnAfterGetRecord()
    begin
        // Color hours — green ≥8, yellow ≥4, red <4
        if Rec."Effective Hours" >= 8 then
            HoursStyleVar := 'Favorable'
        else
            if Rec."Effective Hours" >= 4 then
                HoursStyleVar := 'Ambiguous'
            else
                HoursStyleVar := 'Unfavorable';

        // Color arrival status
        if Rec."Arrival" = 'On Time' then
            ArrivalStyleVar := 'Favorable'
        else
            if Rec."Arrival" = '' then
                ArrivalStyleVar := 'Standard'
            else
                ArrivalStyleVar := 'Unfavorable';
    end;

    procedure SetUserFilter(UserId: Code[50])
    begin
        CurrentUserFilter := UserId;
        Rec.SetRange("User ID", UserId);
        CurrPage.Update(false);
    end;

    local procedure ApplyFiltersProc()
    begin
        // Reset all filters first
        Rec.SetRange("User ID", CurrentUserFilter);

        // Apply date range filter
        if (FilterFromDateVar <> 0D) and (FilterToDateVar <> 0D) then
            Rec.SetRange("Entry Date", FilterFromDateVar, FilterToDateVar)
        else
            if FilterFromDateVar <> 0D then
                Rec.SetFilter("Entry Date", '>=%1', FilterFromDateVar)
            else
                if FilterToDateVar <> 0D then
                    Rec.SetFilter("Entry Date", '<=%1', FilterToDateVar);

        // Apply status filter
        case FilterStatusVar of
            FilterStatusVar::Open:
                Rec.SetRange(Status, Rec.Status::Open);
            FilterStatusVar::Closed:
                Rec.SetRange(Status, Rec.Status::Closed);
        end;

        CurrPage.Update(false);
    end;

    local procedure ClearFiltersProc()
    begin
        FilterFromDateVar := 0D;
        FilterToDateVar := 0D;
        FilterStatusVar := FilterStatusVar::" ";
        Rec.SetRange("Entry Date");
        Rec.SetRange(Status);
        if CurrentUserFilter <> '' then
            Rec.SetRange("User ID", CurrentUserFilter);
        CurrPage.Update(false);
    end;

    local procedure ExportToExcelProc()
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        RowNo: Integer;
        FileNameTxt: Text;
    begin
        TempExcelBuffer.DeleteAll();
        RowNo := 1;

        // ── HEADER ROW ──
        TempExcelBuffer.NewRow();
        TempExcelBuffer.AddColumn('Date', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('User ID', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Clock In', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Clock Out', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Effective Hours', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Arrival Status', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);

        // ── DATA ROWS ──
        if Rec.FindSet() then
            repeat
                TempExcelBuffer.NewRow();
                TempExcelBuffer.AddColumn(Format(Rec."Entry Date"), false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(Rec."User ID", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(Format(Rec."Clock In Time"), false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(Format(Rec."Clock Out Time"), false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(Rec."Effective Hours", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
                TempExcelBuffer.AddColumn(Rec."Arrival", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            until Rec.Next() = 0;

        // ── CREATE EXCEL FILE ──
        FileNameTxt := 'Attendance_Log_' + Format(Today, 0, '<Year4><Month,2><Day,2>');
        TempExcelBuffer.CreateNewBook('Attendance Log');
        TempExcelBuffer.WriteSheet('Attendance', CompanyName, UserId());
        TempExcelBuffer.CloseBook();
        TempExcelBuffer.SetFriendlyFilename(FileNameTxt);
        TempExcelBuffer.OpenExcel();
    end;
}