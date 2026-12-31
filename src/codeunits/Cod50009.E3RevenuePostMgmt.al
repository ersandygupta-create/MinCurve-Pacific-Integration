codeunit 50009 "E3 Revenue Post Mgmt."
{
    TableNo = "E3 HIS Revenue Header";

    trigger OnRun()
    var
        IntegrationSetup: Record "E3 HIS Integartion Setup";
    begin
        if ReadSchedulerSetup then begin
            IntegrationSetup.Get();
            if not IntegrationSetup."Rev./Rev.Cancel Direct Post" then begin
                IntegrationMgmt.InitRevenueInvoice(Rec."Record Type", Rec."Document Type", Rec."Document No.");
                exit;
            end;
        end;

        xRevHeader.Copy(Rec);
        PostLine(xRevHeader);
        Rec := xRevHeader;
    end;

    procedure UseSchedulerSetup()
    begin
        ReadSchedulerSetup := true;
    end;

    local procedure PostLine(var RevHeader: Record "E3 HIS Revenue Header")
    begin
        Clear(IntegrationMgmt);
        IntegrationMgmt.CreateAndPostRevenueInvoice(RevHeader);
    end;

    var
        xRevHeader: Record "E3 HIS Revenue Header";
        IntegrationMgmt: Codeunit "E3 HIS Integration Mgmt.";
        ReadSchedulerSetup: Boolean;
}
