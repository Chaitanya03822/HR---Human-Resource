pageextension 50140 "HR Role Center Ext" extends "Business Manager Role Center"
{
    actions
    {
        addlast(Sections)
        {
            group(HRSection)
            {
                Caption = 'Human Resources';
                Image = HumanResources;

                action(EmployeesNav)
                {
                    Caption = 'Employees';
                    ApplicationArea = All;
                    Image = Employee;
                    RunObject = page "Employee List";
                }
                action(LeaveRequestNav)
                {
                    Caption = 'Leave Requests';
                    ApplicationArea = All;
                    Image = Absence;
                    RunObject = page "Leave Request List";
                }
                action(TimeClockNav)
                {
                    Caption = 'Employee Time Clock';
                    ApplicationArea = All;
#pragma warning disable AL0482
                    Image = Clock;
#pragma warning restore AL0482
                    RunObject = page "Employee Time Clock";
                }
                action(AttendanceLogNav)
                {
                    Caption = 'Attendance Log';
                    ApplicationArea = All;
                    Image = Entries;
                    RunObject = page "Attendance Log Page";
                }
                action(PayrollCalcNav)
                {
                    Caption = 'USA Payroll Calculator';
                    ApplicationArea = All;
                    Image = Calculate;
                    RunObject = page "Payroll Calculator";
                }
                action(PayrollPreviewNav)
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
    }
}