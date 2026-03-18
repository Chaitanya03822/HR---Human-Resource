page 50116 "Employee Time Clock"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Documents;
    Caption = 'Employee Time Clock';

    layout
    {
        area(Content)
        {
            group(UserSelection)
            {
                Caption = 'User Information';

                field(SelectedUserIdField; SelectedUserIdVar)
                {
                    ApplicationArea = All;
                    Caption = 'User ID';
                    Editable = true;

                    // ← Auto loads user when typed manually
                    trigger OnValidate()
                    begin
                        GetUserDetailsProc();
                        RefreshAttendanceLogProc();
                    end;

                    // ← Opens User Lookup dropdown
                    trigger OnLookup(var Text: Text): Boolean
                    var
                        UserRec: Record "User";
                    begin
                        if Page.RunModal(Page::"User Lookup", UserRec) = Action::LookupOK then begin
                            SelectedUserIdVar := UserRec."User Name";
                            Text := UserRec."User Name";
                            GetUserDetailsProc();
                            RefreshAttendanceLogProc();
                            exit(true);
                        end;
                        exit(false);
                    end;
                }

                field(UserNameField; UserNameVar)
                {
                    ApplicationArea = All;
                    Caption = 'User Name';
                    Editable = false;
                }

                field(UserEmailField; UserEmailVar)
                {
                    ApplicationArea = All;
                    Caption = 'Email';
                    Editable = false;
                }
            }

            group(TimeDisplay)
            {
                Caption = 'Current Status';

                field(CurrentTimeField; CurrentTimeVar)
                {
                    ApplicationArea = All;
                    Caption = 'Current Time';
                    Editable = false;
                }

                field(CurrentDateField; CurrentDateVar)
                {
                    ApplicationArea = All;
                    Caption = 'Current Date';
                    Editable = false;
                }

                field(ClockStatusField; ClockStatusVar)
                {
                    ApplicationArea = All;
                    Caption = 'Status';
                    Editable = false;
                    StyleExpr = ClockStatusStyleVar;
                }

                field(TotalHoursField; TotalHoursVar)
                {
                    ApplicationArea = All;
                    Caption = 'Total Hours Today';
                    Editable = false;
                }
            }

            part(AttendanceLog; "Employee Attendance Log")
            {
                ApplicationArea = All;
                Caption = 'Attendance History';
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SelectUserAction)
            {
                Caption = 'Select User';
                ApplicationArea = All;
                Image = Employee;
                trigger OnAction()
                begin
                    GetUserDetailsProc();
                    RefreshAttendanceLogProc();
                end;
            }
            action(ClockInAction)
            {
                Caption = 'Clock In';
                ApplicationArea = All;
                Image = Register;
                Enabled = (SelectedUserIdVar <> '');
                trigger OnAction()
                begin
                    if SelectedUserIdVar = '' then
                        Error('Please select a User ID first');
                    DoClockInProc();
                end;
            }
            action(ClockOutAction)
            {
                Caption = 'Clock Out';
                ApplicationArea = All;
                Image = Stop;
                Enabled = (SelectedUserIdVar <> '');
                trigger OnAction()
                begin
                    if SelectedUserIdVar = '' then
                        Error('Please select a User ID first');
                    DoClockOutProc();
                end;
            }
            action(RefreshAction)
            {
                Caption = 'Refresh';
                ApplicationArea = All;
                Image = Refresh;
                trigger OnAction()
                begin
                    RefreshDisplayProc();
                    RefreshAttendanceLogProc();
                end;
            }
        }

        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = '';

                actionref(SelectUser_Promoted; SelectUserAction) { }
                actionref(ClockIn_Promoted; ClockInAction) { }
                actionref(ClockOut_Promoted; ClockOutAction) { }
                actionref(Refresh_Promoted; RefreshAction) { }
            }
        }
    }

    var
        SelectedUserIdVar: Code[50];
        UserNameVar: Text[100];
        UserEmailVar: Text[200];
        CurrentTimeVar: Text;
        CurrentDateVar: Text;
        ClockStatusVar: Text;
        ClockStatusStyleVar: Text;
        TotalHoursVar: Text;

    trigger OnOpenPage()
    begin
        RefreshDisplayProc();
    end;

    local procedure GetUserDetailsProc()
    var
        UserRec: Record "User";
    begin
        if SelectedUserIdVar = '' then begin
            UserNameVar := '';
            UserEmailVar := '';
            exit;
        end;
        UserRec.SetRange("User Name", SelectedUserIdVar);
        if UserRec.FindFirst() then begin
            UserNameVar := UserRec."Full Name";
            UserEmailVar := UserRec."Contact Email";
        end else begin
            UserNameVar := '';
            UserEmailVar := '';
            Message('User %1 not found.', SelectedUserIdVar);
        end;
    end;

    local procedure RefreshDisplayProc()
    begin
        CurrentTimeVar := Format(CurrentDateTime, 0, '<Hours24,2>:<Minutes,2>:<Seconds,2>');
        CurrentDateVar := Format(Today, 0, '<Weekday Text>, <Day,2> <Month Text> <Year4>');
        UpdateClockStatusProc();
    end;

    local procedure UpdateClockStatusProc()
    var
        TimeEntry: Record " Matrix Time Entry Record";
    begin
        TimeEntry.SetRange("User ID", SelectedUserIdVar);
        TimeEntry.SetRange("Entry Date", Today);
        TimeEntry.SetRange(Status, TimeEntry.Status::Open);

        if TimeEntry.FindFirst() then begin
            ClockStatusVar := 'Clocked In';
            ClockStatusStyleVar := 'Favorable';
            TotalHoursVar := Format(
                (CurrentDateTime - TimeEntry."Clock In Time") / 3600000,
                0, '<Precision,2:2>') + ' hours';
        end else begin
            ClockStatusVar := 'Clocked Out';
            ClockStatusStyleVar := 'Unfavorable';
            TimeEntry.SetRange(Status);
            TimeEntry.SetRange(Status, TimeEntry.Status::Closed);
            if TimeEntry.FindLast() then
                TotalHoursVar := Format(
                    TimeEntry."Gross Hours", 0, '<Precision,2:2>') + ' hours'
            else
                TotalHoursVar := '0 hours';
        end;
    end;

    local procedure DoClockInProc()
    var
        TimeEntry: Record " Matrix Time Entry Record";
    begin
        TimeEntry.SetRange("User ID", SelectedUserIdVar);
        TimeEntry.SetRange("Entry Date", Today);
        TimeEntry.SetRange(Status, TimeEntry.Status::Open);

        if not TimeEntry.IsEmpty then
            Error('User is already clocked in today');

        TimeEntry.Init();
        TimeEntry."User ID" := SelectedUserIdVar;
        TimeEntry."Entry Date" := Today;
        TimeEntry."Clock In Time" := CurrentDateTime;
        TimeEntry.Status := TimeEntry.Status::Open;
        TimeEntry.Insert(true);

        Message('Clocked In successfully at %1',
            Format(CurrentDateTime, 0, '<Hours24,2>:<Minutes,2>'));
        RefreshDisplayProc();
        RefreshAttendanceLogProc();
    end;

    local procedure DoClockOutProc()
    var
        TimeEntry: Record " Matrix Time Entry Record";
        Hours: Decimal;
    begin
        TimeEntry.SetRange("User ID", SelectedUserIdVar);
        TimeEntry.SetRange("Entry Date", Today);
        TimeEntry.SetRange(Status, TimeEntry.Status::Open);

        if TimeEntry.FindFirst() then begin
            TimeEntry."Clock Out Time" := CurrentDateTime;
            TimeEntry.Status := TimeEntry.Status::Closed;
            Hours := (TimeEntry."Clock Out Time" - TimeEntry."Clock In Time") / 3600000;
            TimeEntry."Gross Hours" := Hours;
            TimeEntry."Effective Hours" := Hours;
            TimeEntry.Arrival := 'On Time';
            TimeEntry.Modify(true);

            Message('Clocked Out. Hours worked: %1h',
                Format(Hours, 0, '<Precision,2:2>'));
            RefreshDisplayProc();
            RefreshAttendanceLogProc();
        end else
            Error('No open time entry found. Please clock in first');
    end;

    local procedure RefreshAttendanceLogProc()
    begin
        CurrPage.AttendanceLog.PAGE.SetUserFilter(SelectedUserIdVar);
    end;
}