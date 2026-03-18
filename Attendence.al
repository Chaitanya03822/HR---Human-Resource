page 50112 "Attendance Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Documents;
    Caption = 'Attendance Record';
    SourceTable = " Matrix Time Entry Record";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                }
                field("Entry Date"; Rec."Entry Date")
                {
                    ApplicationArea = All;
                }
                field("Clock In Time"; Rec."Clock In Time")
                {
                    ApplicationArea = All;
                }
                field("Clock Out Time"; Rec."Clock Out Time")
                {
                    ApplicationArea = All;
                }
                field("Gross Hours"; Rec."Gross Hours")
                {
                    ApplicationArea = All;
                }
                field("Status"; Rec."Status")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}