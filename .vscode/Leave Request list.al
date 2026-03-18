page 50138 "Leave Request List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Leave Request";
    Caption = 'Leave Requests';
    CardPageId = "Leave Request Card";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field("Employee No."; Rec."Employee No.")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("Leave Type"; Rec."Leave Type")
                {
                    ApplicationArea = All;
                }
                field("Start Date"; Rec."Start Date")
                {
                    ApplicationArea = All;
                }
                field("End Date"; Rec."End Date")
                {
                    ApplicationArea = All;
                }
                field("Total Days"; Rec."Total Days")
                {
                    ApplicationArea = All;
                }
                field("Status"; Rec."Status")
                {
                    ApplicationArea = All;
                    StyleExpr = StatusStyle;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NewRequest)
            {
                Caption = 'New Leave Request';
                ApplicationArea = All;
                Image = New;
                RunObject = page "Leave Request Card";
                RunPageMode = Create;
            }
            action(Approve)
            {
                Caption = 'Approve';
                ApplicationArea = All;
                Image = Approve;

                trigger OnAction()
                begin
                    if Rec.Status <> Rec.Status::Pending then
                        Error('Only Pending requests can be approved.');
                    Rec.Status := Rec.Status::Approved;
                    Rec."Approved By" := UserId();
                    Rec."Approved Date" := Today();
                    Rec.Modify(true);
                    Message('Leave Request %1 has been Approved.', Rec."Entry No.");
                end;
            }
            action(Reject)
            {
                Caption = 'Reject';
                ApplicationArea = All;
                Image = Reject;

                trigger OnAction()
                begin
                    if Rec.Status <> Rec.Status::Pending then
                        Error('Only Pending requests can be rejected.');
                    Rec.Status := Rec.Status::Rejected;
                    Rec.Modify(true);
                    Message('Leave Request %1 has been Rejected.', Rec."Entry No.");
                end;
            }
        }
    }

    var
        StatusStyle: Text;

    trigger OnAfterGetRecord()
    begin
        case Rec.Status of
            Rec.Status::Approved:
                StatusStyle := 'Favorable';
            Rec.Status::Rejected:
                StatusStyle := 'Unfavorable';
            Rec.Status::Pending:
                StatusStyle := 'Ambiguous';
            else
                StatusStyle := 'Standard';
        end;
    end;
}

page 50132 "Leave Request Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "Leave Request";
    Caption = 'Leave Request';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Employee No."; Rec."Employee No.")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("Leave."; Rec.leave)
                { ApplicationArea = All; }
                field("Employee Name."; Rec."Employee Name.")
                {
                    ApplicationArea = All;
                }
                field("Leave Type"; Rec."Leave Type")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("Start Date"; Rec."Start Date")
                {
                    ApplicationArea = All;
                }
                field("End Date"; Rec."End Date")
                {
                    ApplicationArea = All;
                }
                field("Total Days"; Rec."Total Days")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Style = Strong;
                }
                field("Status"; Rec."Status")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Notes"; Rec."Notes")
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
            }
            group(Approval)
            {
                Caption = 'Approval Info';
                field("Approved By"; Rec."Approved By")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Approved Date"; Rec."Approved Date")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }
}


