// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

abstract contract InsuranceAbstract
{
    //Public Variables 
    uint public  policyID;  
    uint public  premID;
    uint public  claimID;
    
    //Structures
    // Policy details Structure and Mapping
    struct polDetail {string polHolName;
                      string polHoldAdd;
                      uint120 polPremAmt;
                      uint120 polCovAmt;
                      string  polDuration;                     
                      string polStatus;
                      uint claimID;  
                      uint premiumID;
                     }
    
    polDetail public poldetail;
    mapping(uint=>polDetail) public PolicyMap;
    
    //Policy Premium strcture and mapping
    struct polPremium{uint policyID;
                    uint premiumAmt;
                    uint premiumPaidAmt;
                    string premiumStatus;
                    uint256 premiumDate;
                    }
    polPremium public polpreium;
    mapping(uint=>polPremium) public PolicyPremiumMap;

    //Claim Structure and Mapping
    struct polClaim {
                    uint120 claimAmt;
                    string  claimReason;
                    string  claimStatus;
                    }   
    polClaim public polclaim; 
    mapping(uint=>polClaim) public polClaimDetails;

     //Event Declarations
    event PolicyIssued( uint indexed policyID,
                        string polHoldName,
                        string polHoldAdd,
                        uint120 polPremAmt,
                        uint120 polCovAmt,
                        string polDuration,
                        string polStatus
                        
                        );
    event PremiumPaid( uint indexed policyID,uint premID,string premiumPaidStatus);  

    //Declare Event for Claim Submission
    event ClaimSubmitted( uint indexed policyID,
                        uint claimID,
                        uint120 claimAmt,
                        string  claimReason
                        );
    //Approved Claim Event  
    event ClaimApproved (uint claimID,string claimStatus);
    //Status Update Event 
    event StatusUpdated(uint policyID,string policyStatus);

    //Functions for the Application
    function issuePolicy(string memory _polHoldName,string memory _polHoldAdd, uint120 _polPremAmt, uint120 _polCovAmt, string memory _polDuration, string memory _polStatus) public virtual returns (uint);
    function getPolicy(uint _policyID) public virtual view returns (string memory HolderName, string memory HoldrAddress,uint premiumamt, string memory status,uint ClaimID,uint premiumID);
    function payPremium(uint _policyID,uint120 _premAmount) public virtual;
    function submitClaim(uint _policyID,uint120 _claimAmt , string memory _claimReason) public virtual;
    function approveClaim(uint _claimID) public virtual;
    function updatePolicyStatus(uint _policyID, string memory _policyStatus) public virtual;
}

contract Insurancelibrary is InsuranceAbstract
{
  
    address public contractOwner =msg.sender;
    //Only Valid insurers can issue the policy
    modifier onlyValidInsurer() 
        {
         require(msg.sender==contractOwner);
     _;
        } 
  
    //Policy issue by insurer
    function issuePolicy(string memory _polHoldName,string memory _polHoldAdd, uint120 _polPremAmt, uint120 _polCovAmt
                       , string memory _polDuration, string memory _polStatus) public override returns (uint)
        {
            policyID ++;
            premID ++;

            PolicyMap[policyID].polHolName   =_polHoldName;
            PolicyMap[policyID].polHoldAdd   = _polHoldAdd;
            PolicyMap[policyID].polPremAmt   = _polPremAmt;
            PolicyMap[policyID].polCovAmt    = _polCovAmt;
            PolicyMap[policyID].polDuration  = _polDuration;
            PolicyMap[policyID].polStatus    = _polStatus;
            PolicyMap[policyID].premiumID    = premID;
            PolicyPremiumMap[premID].policyID = policyID;
            PolicyPremiumMap[premID].premiumAmt = _polPremAmt;
            PolicyPremiumMap[premID].premiumDate = block.timestamp;
            PolicyPremiumMap[premID].premiumStatus = "Pending";
           
            emit PolicyIssued(policyID,_polHoldName,_polHoldAdd,_polPremAmt,_polCovAmt,_polDuration,_polStatus);
       
       }      
  
    //Receive Payment and Update Amount
    function payPremium(uint _policyID,uint120 _premAmount) public override
        {
            uint pPremeiumID = PolicyMap[_policyID].premiumID;
            uint premiumAmt = PolicyPremiumMap[pPremeiumID].premiumAmt;
            string memory pStatus = PolicyMap[_policyID].polStatus; 

            if (premiumAmt == _premAmount && keccak256(bytes(pStatus)) == keccak256(bytes("Active"))) 
            {
                // To be check if Premium Amount to be deducted from Account
                //payable(msg.sender).transfer(_premAmount);

                PolicyPremiumMap[premID].premiumPaidAmt = _premAmount;
                PolicyPremiumMap[premID].premiumDate = block.timestamp;
                PolicyPremiumMap[premID].premiumStatus = "Paid";
                emit PremiumPaid(_policyID,premID,"Premium Piad");
            
            }
        }
    //PolicyHolder Submit Claims
    function submitClaim(uint _policyID,uint120 _claimAmt , string memory _claimReason) public override 
        {
    
            string memory pStatus = PolicyMap[_policyID].polStatus; 
            if (keccak256(bytes(pStatus)) == keccak256(bytes("Active"))) 
            {
                claimID ++;
                polClaimDetails[claimID].claimAmt = _claimAmt;
                polClaimDetails[claimID].claimReason = _claimReason;
                polClaimDetails[claimID].claimStatus = "Submitted";
                PolicyMap[_policyID].claimID = claimID;
                emit ClaimSubmitted(_policyID,claimID, _claimAmt, _claimReason);
            
            }
        } 
    //Insurance Company Approve Claims
    function approveClaim(uint _claimID) public override
        {
            string memory claimStatus = polClaimDetails[_claimID].claimStatus;
            if (keccak256(bytes(claimStatus)) != keccak256(bytes("Approved"))) {
                polClaimDetails[_claimID].claimStatus = "Approved";
                emit ClaimApproved(_claimID, "Approved");
            }else {
                polClaimDetails[_claimID].claimStatus = "Rejected";
                emit ClaimApproved(_claimID, "Rejected");
            }

        }
    //Insurance Company Approve Claims
    function updatePolicyStatus(uint _policyID, string memory _policyStatus) public override
        {
            PolicyMap[_policyID].polStatus = _policyStatus;
            emit StatusUpdated(_policyID, _policyStatus);

        }
    // Pay Claim to insurers    
    function payClaim(uint256 _claimID) public onlyValidInsurer {
        polClaim storage claim = polClaimDetails[_claimID];

        // Ensure claim exists and is approved
        require(
            keccak256(bytes(claim.claimStatus)) == keccak256(bytes("Approved")),
            "Claim is not in Approved State "
        );

        // Get policy details linked to this claim
        uint256 policyID = PolicyMap[_claimID].claimID;
        polDetail storage policy = PolicyMap[policyID];

        // Ensure policy is active
        require(
            keccak256(bytes(policy.polStatus)) == keccak256(bytes("Active")),
            "Policy not active"
        );

        // Transfer claim amount (assuming contract holds funds)
        payable(msg.sender).transfer(claim.claimAmt);

        // Update claim status
        claim.claimStatus = "Paid";

        emit ClaimApproved(_claimID, "Paid");
    }
    function getPolicy(uint _policyID) public view override returns (string memory HolderName, string memory HoldrAddress,uint premiumamt, string memory status,uint ClaimID,uint premiumID) 
    {
        return (PolicyMap[_policyID].polHolName,
                PolicyMap[_policyID].polHoldAdd, 
                PolicyMap[_policyID].polPremAmt,
                PolicyMap[_policyID].polStatus,
                PolicyMap[_policyID].claimID,
                PolicyMap[_policyID].premiumID
        ); 
    }
}