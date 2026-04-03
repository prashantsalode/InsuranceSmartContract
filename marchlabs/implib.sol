// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./Mathlibrary.sol";
contract implib
{
function addN(uint x,uint y) external  pure returns(uint)
    {
        return Mathlibrary.addition(x,y);
    }
function SubN(uint x, uint y) external pure returns (uint)
    {
        return Mathlibrary.subtraction(x,y);
    }    
function MulN(uint x, uint y) external pure returns (uint)
    {
        return Mathlibrary.Multiply(x,y);
    }    

}