
# Active Directory Lab Setup Guide

## Step 1: Install Windows Server
Install Windows Server in VirtualBox or VMware.

## Step 2: Configure Static IP
Assign a static IP address to the server.

## Step 3: Install AD DS Role
1. Open Server Manager
2. Click Add Roles and Features
3. Select Active Directory Domain Services
4. Install

## Step 4: Promote to Domain Controller
Create a new forest:
lab.local

## Step 5: Create Organizational Units
Create:
- IT
- HR
- Finance

## Step 6: Create Users
Use Active Directory Users and Computers or PowerShell.

## Step 7: Join Windows Client to Domain
Join Windows 10/11 machine to:
lab.local

## Step 8: Configure Group Policy
Create password policies and desktop restrictions.

## Step 9: Shared Folder Permissions
Create a shared folder and apply NTFS permissions.
