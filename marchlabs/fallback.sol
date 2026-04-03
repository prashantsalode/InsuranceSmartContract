// SPDX-License-Identifier: MIT 

pragma solidity ^0.8.0;

//Main Contract

contract FF{

    event log(string message);

    fallback() external payable {

        emit log("Fallback Function Executed");

    }

    function getbalance() public view returns(uint){

        return address(this).balance;

    }

}

//Supporting + Executor Contract

contract test{

    address payable scaddress;

    constructor(address payable _addr){

        scaddress=_addr;

    }

    //Function to call Fallback Function

    function callFF() public payable {

        //, is indication that ignoring remaining values

        //msg.value --> the amount of EThers

        (bool status,)=scaddress.call{value:msg.value}("Sending Ethers");

        require (status, "Fallback Function call failed");

    }

}