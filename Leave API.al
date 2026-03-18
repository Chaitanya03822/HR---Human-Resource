page 50140 "Leave Request API"
{
    PageType = API;
    APIPublisher = 'ck38';
    APIGroup = 'hr';
    APIVersion = 'v1.0';
    EntityName = 'leaveRequest';
    EntitySetName = 'leaveRequests';
    SourceTable = "Leave Request";
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(entryNo; Rec."Entry No.") { }
                field(employeeNo; Rec."Employee No.") { }
                field(employeeName; Rec."Employee Name.") { }
                field(leaveType; Rec."Leave Type") { }
                field(startDate; Rec."Start Date") { }
                field(endDate; Rec."End Date") { }
                field(totalDays; Rec."Total Days") { }
                field(status; Rec."Status") { }
                field(notes; Rec."Notes") { }
                field(approvedBy; Rec."Approved By") { }
                field(approvedDate; Rec."Approved Date") { }
                field(managerApproval; Rec."Manager Approval") { }
                field(hrApproval; Rec."HR Approval") { }
                field(reason; Rec."Reason") { }
                field(fmlaEligible; Rec."FMLA Eligible") { }
                field(doctorNoteRequired; Rec."Doctor Note Required") { }
                field(leave; Rec.leave) { }
            }
        }
    }
}