// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Escrow {
    address public client;
    address public freelancer;
    uint    public amount;

    enum state { AWAITING_PAYMENT, AWAITING_WORK, COMPLETE, REFUNDED }

    state public currentState;

    constructor(address _freelancer){
        client = msg.sender;
        freelancer = _freelancer;
        currentState = state.AWAITING_PAYMENT;
    }

    function deposit() public payable {
        require(msg.sender == client, "Only client can deposit");
        require(currentState == state.AWAITING_PAYMENT, "Already deposited");

        amount = msg.value;
        currentState = state.AWAITING_WORK;
    }


    function approveWork() public {
        require(msg.sender == client, "only client can approve");
        require(currentState == state.AWAITING_WORK, "Nothing to approve");
        
        currentState = state.COMPLETE;
        (bool success, ) = payable(freelancer).call{ value: amount}("");
        require(success, "Transaction Failed");
    }

    function refund() public {
        require(msg.sender == client, "Only client can refund");
        require(currentState == state.AWAITING_WORK, "Cannot refund now");
        currentState = state.REFUNDED;
        (bool success, ) = payable(client).call{value: amount}("");
        require(success, "Refund to client failed");
    }
}