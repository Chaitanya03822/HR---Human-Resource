page 50133 "Payroll Calculator"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Tasks;
    Caption = 'USA Payroll Calculator';

    layout
    {
        area(Content)
        {
            group(PayrollInput)
            {
                Caption = 'Employee & Pay Period';

                field(EmployeeNo; EmployeeNo)
                {
                    ApplicationArea = All;
                    Caption = 'Employee No.';
                    TableRelation = Employee;
                    trigger OnValidate()
                    begin
                        if EmployeeNo <> '' then begin
                            Employee.Get(EmployeeNo);
                            EmployeeName := Employee."First Name" + ' ' + Employee."Last Name";
                            FilingStatus := Employee."W4 Filing Status";
                        end;
                    end;
                }
                field(EmployeeName; EmployeeName)
                {
                    ApplicationArea = All;
                    Caption = 'Employee Name';
                    Editable = false;
                }
                field(PayPeriodStart; PayPeriodStart)
                {
                    ApplicationArea = All;
                    Caption = 'Pay Period Start';
                }
                field(PayPeriodEnd; PayPeriodEnd)
                {
                    ApplicationArea = All;
                    Caption = 'Pay Period End';
                }
                field(FilingStatus; FilingStatus)
                {
                    ApplicationArea = All;
                    Caption = 'W4 Filing Status';
                    OptionCaption = 'Single,Married Filing Jointly,Head of Household';
                }
                field(Allowances; Allowances)
                {
                    ApplicationArea = All;
                    Caption = 'Allowances';
                }
            }

            group(PayrollResults)
            {
                Caption = 'Payroll Results';

                field(GrossPay; GrossPay)
                {
                    ApplicationArea = All;
                    Caption = 'Gross Pay ($)';
                    Editable = false;
                    Style = Strong;
                }
                field(FederalTax; FederalTax)
                {
                    ApplicationArea = All;
                    Caption = 'Federal Tax ($)';
                    Editable = false;
                    Style = Unfavorable;
                }
                field(FICATax; FICATax)
                {
                    ApplicationArea = All;
                    Caption = 'FICA Tax ($)';
                    Editable = false;
                    Style = Unfavorable;
                }
                field(TotalDeductions; TotalDeductions)
                {
                    ApplicationArea = All;
                    Caption = 'Total Deductions ($)';
                    Editable = false;
                    Style = Unfavorable;
                }
                field(NetPay; NetPay)
                {
                    ApplicationArea = All;
                    Caption = 'NET PAY ($)';
                    Editable = false;
                    Style = Favorable;
                }
            }

            group(Breakdown)
            {
                Caption = 'Tax Breakdown';

                field(SocialSecurity; SocialSecurity)
                {
                    ApplicationArea = All;
                    Caption = 'Social Security (6.2%)';
                    Editable = false;
                }
                field(Medicare; Medicare)
                {
                    ApplicationArea = All;
                    Caption = 'Medicare (1.45%)';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Calculate)
            {
                Caption = 'Calculate Payroll';
                ApplicationArea = All;
                Image = Calculate;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    ValidateInputs();
                    RunPayrollCalculation();
                end;
            }
            action(Reset)
            {
                Caption = 'Reset';
                ApplicationArea = All;
                Image = Refresh;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    ClearAll();
                    Message('Form has been reset.');
                end;
            }
        }
    }

    var
        Employee: Record Employee;
        EmployeeNo: Code[20];
        EmployeeName: Text[100];
        PayPeriodStart: Date;
        PayPeriodEnd: Date;
        FilingStatus: Option Single,"Married Filing Jointly","Head of Household";
        Allowances: Integer;
        GrossPay: Decimal;
        FederalTax: Decimal;
        FICATax: Decimal;
        SocialSecurity: Decimal;
        Medicare: Decimal;
        TotalDeductions: Decimal;
        NetPay: Decimal;
        PayrollCalc: Codeunit "USA Payroll Calculator";

    local procedure ValidateInputs()
    begin
        if EmployeeNo = '' then
            Error('Please enter an Employee No.');
        if PayPeriodStart = 0D then
            Error('Please enter a Pay Period Start date.');
        if PayPeriodEnd = 0D then
            Error('Please enter a Pay Period End date.');
        if PayPeriodEnd < PayPeriodStart then
            Error('Pay Period End cannot be before Pay Period Start.');
    end;

    local procedure RunPayrollCalculation()
    begin
        // Calculate Gross Pay
        GrossPay := PayrollCalc.CalculateGrossPay(EmployeeNo, PayPeriodStart, PayPeriodEnd);

        // Calculate Federal Tax
        FederalTax := PayrollCalc.CalculateFederalTax(GrossPay, FilingStatus, Allowances);

        // Calculate FICA breakdown
        SocialSecurity := GrossPay * 0.062;
        Medicare := GrossPay * 0.0145;
        FICATax := PayrollCalc.CalculateFICA(GrossPay);

        // Calculate Net Pay
        TotalDeductions := FederalTax + FICATax;
        NetPay := GrossPay - TotalDeductions;

        Message('Payroll calculated successfully for %1!\n\nGross Pay: $%2\nFederal Tax: $%3\nFICA: $%4\nNet Pay: $%5',
            EmployeeName,
            Round(GrossPay, 0.01),
            Round(FederalTax, 0.01),
            Round(FICATax, 0.01),
            Round(NetPay, 0.01));
    end;
}