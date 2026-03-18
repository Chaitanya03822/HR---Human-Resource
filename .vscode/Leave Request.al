table 50131 "Leave Request"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(22; "leave"; Text[200]) { }
        field(2; "Employee No."; Text[200]) { }
        field(21; "Employee Name."; Text[200]) { }
        field(3; "Leave Type"; Option)
        {
            OptionMembers = "PTO","Sick Leave","FMLA","Bereavement","Jury Duty","Unpaid Leave","Maternity","Paternity";
        }
        field(4; "Start Date"; Date)
        {
            trigger OnValidate()
            begin
                CalculateTotalDays();
            end;
        }
        field(5; "End Date"; Date)
        {
            trigger OnValidate()
            begin
                CalculateTotalDays();
            end;
        }
        field(6; "Total Days"; Decimal) { Editable = false; }
        field(7; "Status"; Option)
        {
            OptionMembers = Pending,Approved,Rejected,Cancelled;
        }
        field(8; "Notes"; Text[250]) { }
        field(9; "Approved By"; Text[50]) { }
        field(10; "Approved Date"; Date) { }

        // RESTORED: These fields were in your original table — cannot remove from BC Cloud
        field(11; "Manager Approval"; Code[50]) { }
        field(12; "HR Approval"; Code[50]) { }
        field(13; "Reason"; Text[250]) { }
        field(14; "FMLA Eligible"; Boolean) { }
        field(15; "Doctor Note Required"; Boolean) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(EmpDate; "Employee No.", "Start Date") { }
    }

    trigger OnInsert()
    begin
        Status := Status::Pending;
    end;

    local procedure CalculateTotalDays()
    begin
        if ("Start Date" <> 0D) and ("End Date" <> 0D) then begin
            if "End Date" < "Start Date" then
                Error('End Date cannot be before Start Date.');
            "Total Days" := ("End Date" - "Start Date") + 1;
        end;
    end;
}


