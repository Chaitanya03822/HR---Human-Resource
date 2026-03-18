page 50134 "Payroll Preview"
{
    PageType = List;
    SourceTable = Employee;
    Caption = 'Payroll Preview';
    UsageCategory = Tasks;
    ApplicationArea = All;
    Editable = false;



    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("First Name"; Rec."First Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Employment Type"; Rec."Employment Type")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Pay Frequency"; Rec."Pay Frequency")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("W4 Filing Status"; Rec."W4 Filing Status")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Hourly Rate"; Rec."Hourly Rate")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(GrossPay; GrossPay)
                {
                    ApplicationArea = All;
                    Caption = 'Gross Pay';
                    Style = Strong;
                }
                field(FederalTax; FederalTax)
                {
                    ApplicationArea = All;
                    Caption = 'Federal Tax';
                    Style = Unfavorable;
                }
                field(FICA; FICA)
                {
                    ApplicationArea = All;
                    Caption = 'FICA (SS + Medicare)';
                    Style = Unfavorable;
                }
                field(K401Deduction; K401Deduction)
                {
                    ApplicationArea = All;
                    Caption = '401K Deduction';
                    Style = Unfavorable;
                }
                field(HealthDeduction; HealthDeduction)
                {
                    ApplicationArea = All;
                    Caption = 'Health Insurance';
                    Style = Unfavorable;
                }
                field(NetPay; NetPay)
                {
                    ApplicationArea = All;
                    Caption = 'Net Pay';
                    Style = Favorable;
                }
                // ✅ NEW Annual Fields
                field(AnnualGross; AnnualGross)
                {
                    ApplicationArea = All;
                    Caption = 'Annual Gross';
                    Style = Strong;
                }
                field(AnnualNet; AnnualNet)
                {
                    ApplicationArea = All;
                    Caption = 'Annual Net';
                    Style = Favorable;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshPayroll)
            {
                Caption = 'Refresh Payroll';
                ApplicationArea = All;
                Image = Refresh;
                trigger OnAction()
                begin
                    CurrPage.Update();
                end;
            }
        }
    }

    var
        PayCalc: Codeunit "USA Payroll Calculator";
        GrossPay: Decimal;
        FederalTax: Decimal;
        FICA: Decimal;
        K401Deduction: Decimal;
        HealthDeduction: Decimal;
        NetPay: Decimal;
        AnnualGross: Decimal;   // ✅ NEW
        AnnualNet: Decimal;   // ✅ NEW

    trigger OnAfterGetRecord()
    begin
        // Reset all values
        GrossPay := 0;
        FederalTax := 0;
        FICA := 0;
        K401Deduction := 0;
        HealthDeduction := 0;
        NetPay := 0;
        AnnualGross := 0;   // ✅ NEW
        AnnualNet := 0;   // ✅ NEW

        // Skip if no hourly rate
        if Rec."Hourly Rate" = 0 then
            exit;

        // Per Period Calculations
        GrossPay := PayCalc.CalculateGrossPay(Rec."No.", CalcDate('<-CM>', Today()), Today());
        FederalTax := PayCalc.CalculateFederalTax(GrossPay, Rec."W4 Filing Status", 1);
        FICA := PayCalc.CalculateFICA(GrossPay);
        K401Deduction := GrossPay * (Rec."401K Contribution %" / 100);

        case Rec."Health Insurance Plan" of
            'HEALTH-BASIC', 'BASIC':
                HealthDeduction := 150;
            'HEALTH-STANDARD', 'STANDARD':
                HealthDeduction := 300;
            'HEALTH-PREMIUM', 'PREMIUM':
                HealthDeduction := 500;
            else
                HealthDeduction := 0;
        end;

        NetPay := GrossPay - FederalTax - FICA - K401Deduction - HealthDeduction;

        // ✅ NEW Annual Calculations
        AnnualGross := PayCalc.CalculateAnnualIncome(Rec."No.");
        AnnualNet := PayCalc.CalculateAnnualNetIncome(Rec."No.");
    end;
}