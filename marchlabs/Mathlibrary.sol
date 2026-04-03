// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

library Mathlibrary 
{
  function addition(uint a, uint b) external pure returns(uint)
  {
    return a+b;
  }
  function subtraction(uint a,uint b) external pure returns(uint)
  {
    require(b<=a,"PLease check the values");
    return a-b;
  }
  function Multiply(uint a,uint b) external pure returns(uint)
  {
    require(b<=a,"PLease check the values");
    return a*b;
  }
}