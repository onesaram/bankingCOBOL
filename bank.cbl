identification division.
program-id. Bank-project.
author. Quanh.

environment division.
input-output section.
file-control.
    select cus assign to 'data/customer.dat'
        organization is line sequential.
    select trans assign to 'data/trans.dat'
        organization is line sequential.
    select noti assign to 'data/notify.dat'
        organization is line sequential.

data division.
file section.
fd cus.
01 cus-record.
    05 mst-acc-id pic X(10).
    05 mst-name pic X(25).
    05 mst-balance pic 9(13)V99.

fd trans.
01 trans-record.
    05 trn-acc-id pic X(10).
    05 trn-type pic X(01).
        88 deposit value 'D'.
        88 withdraw value 'W'.
    05 trn-amount pic 9(13)V99.

fd noti.
01 noti-record.
    05 new-mst-acc-id pic X(10).
    05 new-mst-name pic X(25).
    05 new-mst-balance pic 9(13)V99.

working-storage section.
01 flags.
    05 eof-cus pic X(01) value 'N'.
    05 eof-trans pic X(01) value 'N'.

01 ws-current-bal pic S9(13)V99 value zero.

procedure division.
main-logic.
    open input cus
         input trans 
         output noti.

    perform read-cus
    perform read-trans

    perform procedure-transactions
        until eof-cus = 'Y' and eof-trans = 'Y'
    close cus trans noti
    display "Giao dịch đã xử lý thành công."
    stop run.

read-cus.
    read cus 
        at end move 'Y' to eof-cus 
    end-read.

read-trans.
    read trans 
        at end move 'Y' to eof-trans 
    end-read.

procedure-transactions.
    evaluate true
        when mst-acc-id = trn-acc-id and eof-cus = 'N'
            and eof-trans = 'N'
            move mst-balance to ws-current-bal
            perform update-balance
            perform read-trans 
        
        when mst-acc-id > trn-acc-id or eof-cus = 'Y'
            if eof-cus = 'N'
                perform write-noti
                perform read-cus 
            end-if 
        
        when mst-acc-id > trn-acc-id or eof-cus = 'Y'
            if eof-trans = 'N'
                display "Error: Tài khoản không tồn tại: " trn-acc-id
                perform read-trans 
            end-if 
    end-evaluate.    
    
update-balance.
    if deposit
        add trn-amount to ws-current-bal
    else if withdraw
        if ws-current-bal >= trn-amount
            subtract trn-amount from ws-current-bal
        else
            display "Error: Tài khoản " mst-acc-id "không đủ số dư để rút."
        end-if
    end-if 
    move ws-current-bal to mst-balance.

write-noti.
    move mst-acc-id to new-mst-acc-id
    move mst-name to new-mst-name
    move mst-balance to new-mst-balance
    write noti-record.
