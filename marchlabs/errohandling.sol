// SPDX-License-Identifier: GPL-3.0

/*pragma solidity >=0.8.9; //Specifying the Compiler version

contract Errorhandling {

uint public balance =100;

function withdrawmoney(uint _amount) public returns(uint){

require(_amount<100, "Not allowed");

balance= balance- _amount;

return balance;

}

}*/

contract Errorhandlingb{

uint public balance =100;

function withdrawmoney(uint _amount) public returns(uint){

if(_amount<balance){

balance= balance- _amount;

}

else

{

revert("This is not allowed");

}

return balance;

}

}