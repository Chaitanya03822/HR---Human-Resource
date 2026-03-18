page 50141 "HR Role Center"
{
    PageType = RoleCenter;
    Caption = 'Human Resources';
    ApplicationArea = All;

    layout
    {
        area(RoleCenter)
        {
            part(HRHeadlinePart; "Headline RC Business Manager")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Sections)
        {
            group(HRGroup)
            {
                Caption = 'Human Resources';
                Image = HumanResources;

                action(EmployeesAction)
                {
                    Caption = 'Employees';
                    ApplicationArea = All;
                    Image = Employee;
                    RunObject = page "Employee List";
                }
                action(LeaveRequestAction)
                {
                    Caption = 'Leave Requests';
                    ApplicationArea = All;
                    Image = Absence;
                    RunObject = page "Leave Request List";
                }
                action(TimeClockAction)
                {
                    Caption = 'Employee Time Clock';
                    ApplicationArea = All;
#pragma warning disable AL0482
                    Image = Clock;
#pragma warning restore AL0482
                    RunObject = page "Employee Time Clock";
                }
                action(AttendanceLogAction)
                {
                    Caption = 'Attendance Log';
                    ApplicationArea = All;
                    Image = Entries;
                    RunObject = page "Attendance Log Page";
                }
                action(PayrollCalcAction)
                {
                    Caption = 'USA Payroll Calculator';
                    ApplicationArea = All;
                    Image = Calculate;
                    RunObject = page "Payroll Calculator";
                }
                action(PayrollPreviewAction)
                {
                    Caption = 'Payroll Preview';
                    ApplicationArea = All;
#pragma warning disable AL0482
                    Image = Preview;
#pragma warning restore AL0482
                    RunObject = page "Payroll Preview";
                }
            }
        }

        area(Processing)
        {
            action(QuickClockIn)
            {
                Caption = 'Quick Clock In/Out';
                ApplicationArea = All;
#pragma warning disable AL0482
                Image = Clock;
#pragma warning restore AL0482
                RunObject = page "Employee Time Clock";
            }
        }
    }
}