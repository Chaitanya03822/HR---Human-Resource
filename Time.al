table 50111 " Matrix Time Entry Record"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry ID"; Integer)
        {
            AutoIncrement = true;
        }
        field(2; "User ID"; Code[50])
        {
        }
        field(3; "Entry Date"; Date)
        {
        }
        field(4; "Clock In Time"; DateTime)
        {
        }
        field(5; "Clock Out Time"; DateTime)
        {
        }
        field(6; "Effective Hours"; Decimal)
        {
        }
        field(7; "Gross Hours"; Decimal)
        {
        }
        field(8; "Status"; Option)
        {
            OptionMembers = Open,Closed;
        }
        field(9; "Arrival"; Text[50])
        {
        }
        field(10; "Notes"; Text[500])
        {
        }
    }

    keys
    {
        key(PK; "Entry ID")
        {
            Clustered = true;
        }
        key(SK1; "User ID", "Entry Date")
        {
        }

    }
}