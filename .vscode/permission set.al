permissionset 50131 "Payroll Permissions"
{
    Assignable = true;
    Caption = 'Payroll Full Access';

    Permissions =
        tabledata "Leave Request" = RIMD,
        table "Leave Request" = X,
        page "Leave Request List" = X,
        page "Leave Request Card" = X,
        page "Payroll Calculator" = X,
        codeunit "USA Payroll Calculator" = X;
}
