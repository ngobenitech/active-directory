
# Create Organizational Units

New-ADOrganizationalUnit -Name "IT"
New-ADOrganizationalUnit -Name "HR"
New-ADOrganizationalUnit -Name "Finance"

# Create Sample Users

New-ADUser `
-Name "John Smith" `
-GivenName "John" `
-Surname "Smith" `
-SamAccountName "jsmith" `
-UserPrincipalName "jsmith@lab.local" `
-AccountPassword (ConvertTo-SecureString "P@ssw0rd123" -AsPlainText -Force) `
-Enabled $true
