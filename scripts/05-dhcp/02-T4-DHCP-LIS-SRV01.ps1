<#
    Máquina : LIS-SRV01 (como ATLANTICA\Administrator)
    Lab 3   : Tarefa 4 · DHCP no LIS-SRV01 e conta dedicada às atualizações de DNS
    Porquê  : - Autorizar no AD impede que um DHCP "pirata" num domínio dê endereços.
              - Âmbito LAN-LISBOA .100-.200 (os servidores ficam abaixo de .100, com IP fixo).
              - Opções 003 (router = ATL-FW01 .254, instalado a 27 dez), 006 (DNS = os dois DCs,
                nunca a firewall, senão os clientes não encontram o domínio) e 015 (domínio).
              - svc-dhcpdns: o DHCP regista no DNS os nomes dos clientes com esta conta sem
                privilégios, em vez da conta de computador do DC (que daria aos registos o dono
                errado e permitiria sequestrar nomes).
    Segredos: a password da svc-dhcpdns é pedida com Read-Host, nunca escrita no script.
#>

$dom  = 'atlantica.pt'
$dc   = 'DC=atlantica,DC=pt'

# Função, grupos de segurança locais (DHCP Administrators/Users) e autorização no AD
Install-WindowsFeature DHCP -IncludeManagementTools
Add-DhcpServerSecurityGroup
Restart-Service DHCPServer
if (-not (Get-DhcpServerInDC | Where-Object DnsName -eq "lis-srv01.$dom")) {
    Add-DhcpServerInDC -DnsName "lis-srv01.$dom" -IPAddress 192.168.10.1
}
# Diz ao Server Manager que a configuração pós-instalação está feita (tira o aviso amarelo)
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12' -Name ConfigurationState -Value 2

# Âmbito e opções
if (-not (Get-DhcpServerv4Scope -ScopeId 192.168.10.0 -ErrorAction SilentlyContinue)) {
    Add-DhcpServerv4Scope -Name 'LAN-LISBOA' -StartRange 192.168.10.100 -EndRange 192.168.10.200 `
        -SubnetMask 255.255.255.0 -LeaseDuration 8.00:00:00 -State Active
}
Set-DhcpServerv4OptionValue -ScopeId 192.168.10.0 -Router 192.168.10.254 -DnsServer 192.168.10.1, 192.168.10.2 -DnsDomain $dom

# Conta de serviço numa OU própria (proposta D13: não é pessoa nem administrador)
$ouSvc = "OU=ContasServico,OU=ATLANTICA,$dc"
if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ouSvc'")) {
    New-ADOrganizationalUnit -Name ContasServico -Path "OU=ATLANTICA,$dc" -Description 'Contas de serviço (sem sessão interativa)'
}
$pw = Read-Host 'Password da conta svc-dhcpdns' -AsSecureString
if (-not (Get-ADUser -Filter "SamAccountName -eq 'svc-dhcpdns'")) {
    New-ADUser -Name svc-dhcpdns -SamAccountName svc-dhcpdns -Path $ouSvc -AccountPassword $pw `
        -Enabled $true -PasswordNeverExpires $true -Description 'DHCP -> registos DNS dos clientes'
}
$cred = [pscredential]::new('ATLANTICA\svc-dhcpdns', $pw)
Set-DhcpServerDnsCredential -Credential $cred -ComputerName "lis-srv01.$dom"

# Verificação
Get-DhcpServerInDC
Get-DhcpServerv4Scope | Format-Table ScopeId, Name, StartRange, EndRange, LeaseDuration, State
Get-DhcpServerv4OptionValue -ScopeId 192.168.10.0 | Format-Table OptionId, Name, Value
Get-DhcpServerDnsCredential
Get-ADUser svc-dhcpdns -Properties MemberOf | Format-List DistinguishedName, MemberOf
