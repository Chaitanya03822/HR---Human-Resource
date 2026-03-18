pageextension 50103 "Employee Card Ext." extends "Employee Card"
{
    layout
    {
        addafter("Job Title")
        {
            field("Hourly Rate"; Rec."Hourly Rate")
            {
                ApplicationArea = All;
            }
            field("Pay Frequency"; Rec."Pay Frequency")
            {
                ApplicationArea = All;
            }
            field("W4 Filing Status"; Rec."W4 Filing Status")
            {
                ApplicationArea = All;
            }
            field("Employment Type"; Rec."Employment Type")
            {
                ApplicationArea = All;
            }
            field("Hire Date"; Rec."Hire Date")
            {
                ApplicationArea = All;
            }
            field("401K Contribution %"; Rec."401K Contribution %")
            {
                ApplicationArea = All;
            }
            field("Health Insurance Plan"; Rec."Health Insurance Plan")
            {
                ApplicationArea = All;
            }
            field("Department Cost Center"; Rec."Department Cost Center")
            {
                ApplicationArea = All;
            }
            field("Federal Tax ID"; Rec."Federal Tax ID")
            {
                ApplicationArea = All;
            }
            field("Direct Deposit Bank"; Rec."Direct Deposit Bank")
            {
                ApplicationArea = All;
            }
            field("Routing Number"; Rec."Routing Number")
            {
                ApplicationArea = All;
            }
        }
    }
}