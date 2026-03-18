tableextension 50100 "Employee Master Ext" extends Employee
{
    fields
    {
        field(50111; "Hourly Rate"; Decimal)
        {
            Caption = 'Hourly Rate';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }
        field(50112; "SSN Number"; Text[11]) { }
        field(50113; "Federal Tax ID"; Text[20]) { }
        field(50114; "Pay Frequency"; Option)
        {
            OptionMembers = Weekly,BiWeekly,SemiMonthly,Monthly;
        }
        field(50115; "W4 Filing Status"; Option)
        {
            OptionMembers = Single,"Married Filing Jointly","Head of Household";
        }
        field(50116; "401K Contribution %"; Decimal) { }
        field(50117; "Health Insurance Plan"; Code[20]) { }
        field(50118; "Department Cost Center"; Code[20]) { }
        field(50119; "Direct Deposit Bank"; Text[50]) { }
        field(50120; "Routing Number"; Text[9]) { }
        field(50121; "Hire Date"; Date) { }
        field(50122; "Employment Type"; Option)
        {
            OptionMembers = "Full-Time","Part-Time",Contract,Temporary;
        }
    }
}


