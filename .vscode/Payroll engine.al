codeunit 50130 "USA Payroll Calculator"
{
    procedure CalculateGrossPay(EmployeeNo: Code[20];
                                 PayPeriodStart: Date;
                                 PayPeriodEnd: Date): Decimal
    var
        Employee: Record Employee;
        TimesheetHours: Decimal;
        OvertimeHours: Decimal;
        GrossPay: Decimal;
        HourlyRate: Decimal;
    begin
        Employee.Get(EmployeeNo);
        HourlyRate := Employee."Hourly Rate";

        case Employee."Employment Type" of

            0: // Full-Time — Fixed Salary
                begin
                    case Employee."Pay Frequency" of
                        0: // Weekly
                            GrossPay := HourlyRate * 40;
                        1: // BiWeekly
                            GrossPay := (HourlyRate * 40) * 2;
                        2: // SemiMonthly
                            GrossPay := (HourlyRate * 40 * 4) / 2;
                        3: // Monthly
                            GrossPay := HourlyRate * 40 * 4;
                        else
                            GrossPay := (HourlyRate * 40) * 2;
                    end;
                end;

            1: // Part-Time — Hourly with Overtime
                begin
                    TimesheetHours := GetRegularHours(EmployeeNo, PayPeriodStart, PayPeriodEnd);
                    GrossPay := HourlyRate * TimesheetHours;
                    OvertimeHours := GetOvertimeHours(EmployeeNo, PayPeriodStart, PayPeriodEnd);
                    GrossPay += (HourlyRate * 1.5) * OvertimeHours;
                end;

            2: // Contract — Actual hours no overtime
                begin
                    TimesheetHours := GetRegularHours(EmployeeNo, PayPeriodStart, PayPeriodEnd);
                    GrossPay := HourlyRate * TimesheetHours;
                end;

            3: // Temporary — Actual hours no overtime
                begin
                    TimesheetHours := GetRegularHours(EmployeeNo, PayPeriodStart, PayPeriodEnd);
                    GrossPay := HourlyRate * TimesheetHours;
                end;

            else
                GrossPay := (HourlyRate * 40) * 2;

        end;

        exit(GrossPay);
    end;

    procedure CalculateFederalTax(GrossPay: Decimal;
                                   FilingStatus: Option;
                                   Allowances: Integer): Decimal
    var
        TaxableWage: Decimal;
        FederalTax: Decimal;
        AnnualGross: Decimal;
    begin
        AnnualGross := GrossPay * 26;
        TaxableWage := AnnualGross - (Allowances * 4300);

        if TaxableWage < 0 then
            TaxableWage := 0;

        case FilingStatus of
            0: // Single
                FederalTax := CalculateSingleBracket(TaxableWage);
            1: // Married Filing Jointly
                FederalTax := CalculateMarriedBracket(TaxableWage);
            2: // Head of Household
                FederalTax := CalculateSingleBracket(TaxableWage);
        end;

        exit(FederalTax / 26);
    end;

    procedure CalculateFICA(GrossPay: Decimal): Decimal
    begin
        exit((GrossPay * 0.062) + (GrossPay * 0.0145));
    end;

    procedure CalculateNetPay(EmployeeNo: Code[20];
                               PayPeriodStart: Date;
                               PayPeriodEnd: Date): Decimal
    var
        Employee: Record Employee;
        GrossPay: Decimal;
        FederalTax: Decimal;
        FICA: Decimal;
        K401Deduction: Decimal;
        HealthDeduction: Decimal;
        NetPay: Decimal;
    begin
        Employee.Get(EmployeeNo);

        GrossPay := CalculateGrossPay(EmployeeNo, PayPeriodStart, PayPeriodEnd);
        FederalTax := CalculateFederalTax(GrossPay, Employee."W4 Filing Status", 1);
        FICA := CalculateFICA(GrossPay);
        K401Deduction := GrossPay * (Employee."401K Contribution %" / 100);

        case Employee."Health Insurance Plan" of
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
        exit(NetPay);
    end;

    // ✅ NEW — Calculate Annual Gross Income
    procedure CalculateAnnualIncome(EmployeeNo: Code[20]): Decimal
    var
        Employee: Record Employee;
        HourlyRate: Decimal;
        AnnualGross: Decimal;
    begin
        Employee.Get(EmployeeNo);
        HourlyRate := Employee."Hourly Rate";

        case Employee."Employment Type" of
            0: // Full-Time
                AnnualGross := HourlyRate * 40 * 52;
            1: // Part-Time — assume 20hrs/week
                AnnualGross := HourlyRate * 20 * 52;
            2: // Contract
                AnnualGross := HourlyRate * 40 * 52;
            3: // Temporary
                AnnualGross := HourlyRate * 40 * 52;
            else
                AnnualGross := HourlyRate * 40 * 52;
        end;

        exit(AnnualGross);
    end;

    // ✅ NEW — Calculate Annual Net Income
    procedure CalculateAnnualNetIncome(EmployeeNo: Code[20]): Decimal
    var
        Employee: Record Employee;
        AnnualGross: Decimal;
        AnnualFederalTax: Decimal;
        AnnualFICA: Decimal;
        AnnualK401: Decimal;
        AnnualHealth: Decimal;
        AnnualNet: Decimal;
    begin
        Employee.Get(EmployeeNo);

        AnnualGross := CalculateAnnualIncome(EmployeeNo);
        AnnualFederalTax := CalculateFederalTax(AnnualGross / 26, Employee."W4 Filing Status", 1) * 26;
        AnnualFICA := CalculateFICA(AnnualGross);
        AnnualK401 := AnnualGross * (Employee."401K Contribution %" / 100);

        case Employee."Health Insurance Plan" of
            'HEALTH-BASIC', 'BASIC':
                AnnualHealth := 150 * 26;
            'HEALTH-STANDARD', 'STANDARD':
                AnnualHealth := 300 * 26;
            'HEALTH-PREMIUM', 'PREMIUM':
                AnnualHealth := 500 * 26;
            else
                AnnualHealth := 0;
        end;

        AnnualNet := AnnualGross - AnnualFederalTax - AnnualFICA - AnnualK401 - AnnualHealth;
        exit(AnnualNet);
    end;

    local procedure GetRegularHours(EmployeeNo: Code[20]; PeriodStart: Date; PeriodEnd: Date): Decimal
    var
        AbsenceLine: Record "Employee Absence";
        TotalHours: Decimal;
    begin
        AbsenceLine.SetRange("Employee No.", EmployeeNo);
        AbsenceLine.SetRange("From Date", PeriodStart, PeriodEnd);
        if AbsenceLine.FindSet() then
            repeat
                TotalHours += AbsenceLine.Quantity;
            until AbsenceLine.Next() = 0;

        if TotalHours > 40 then
            TotalHours := 40;

        exit(TotalHours);
    end;

    local procedure GetOvertimeHours(EmployeeNo: Code[20]; PeriodStart: Date; PeriodEnd: Date): Decimal
    var
        AbsenceLine: Record "Employee Absence";
        TotalHours: Decimal;
    begin
        AbsenceLine.SetRange("Employee No.", EmployeeNo);
        AbsenceLine.SetRange("From Date", PeriodStart, PeriodEnd);
        if AbsenceLine.FindSet() then
            repeat
                TotalHours += AbsenceLine.Quantity;
            until AbsenceLine.Next() = 0;

        if TotalHours > 40 then
            exit(TotalHours - 40);

        exit(0);
    end;

    local procedure CalculateSingleBracket(TaxableWage: Decimal): Decimal
    begin
        case true of
            TaxableWage <= 11600:
                exit(TaxableWage * 0.10);
            TaxableWage <= 47150:
                exit(1160 + (TaxableWage - 11600) * 0.12);
            TaxableWage <= 100525:
                exit(5426 + (TaxableWage - 47150) * 0.22);
            TaxableWage <= 191950:
                exit(17168 + (TaxableWage - 100525) * 0.24);
            TaxableWage <= 243725:
                exit(39110 + (TaxableWage - 191950) * 0.32);
            TaxableWage <= 609350:
                exit(55678 + (TaxableWage - 243725) * 0.35);
            else
                exit(183647 + (TaxableWage - 609350) * 0.37);
        end;
    end;

    local procedure CalculateMarriedBracket(TaxableWage: Decimal): Decimal
    begin
        case true of
            TaxableWage <= 23200:
                exit(TaxableWage * 0.10);
            TaxableWage <= 94300:
                exit(2320 + (TaxableWage - 23200) * 0.12);
            TaxableWage <= 201050:
                exit(10852 + (TaxableWage - 94300) * 0.22);
            TaxableWage <= 383900:
                exit(34337 + (TaxableWage - 201050) * 0.24);
            TaxableWage <= 487450:
                exit(78221 + (TaxableWage - 383900) * 0.32);
            TaxableWage <= 731200:
                exit(111357 + (TaxableWage - 487450) * 0.35);
            else
                exit(196669 + (TaxableWage - 731200) * 0.37);
        end;
    end;
}