# Valores comuns a todos os scripts do projeto.
# Mudar aqui, nunca nos scripts.
@{
    DomainName    = 'atlantica.pt'
    NetBIOS       = 'ATLANTICA'
    DomainDN      = 'DC=atlantica,DC=pt'
    RootOU        = 'ATLANTICA'

    # No VMware a placa chama-se Ethernet0; no Hyper-V seria Ethernet.
    InterfaceAlias = 'Ethernet0'
    PrefixLength   = 24

    Lisboa = @{
        Subnet  = '192.168.10.0/24'
        Gateway = '192.168.10.254'
        DC01    = '192.168.10.1'
        DC02    = '192.168.10.2'
        PC01    = '192.168.10.3'
        FS01    = '192.168.10.5'
    }

    Porto = @{
        Subnet  = '192.168.20.0/24'
        Gateway = '192.168.20.254'
        DC03    = '192.168.20.1'
    }

    Faro  = @{ Subnet = '192.168.30.0/24' }
    Evora = @{ Subnet = '192.168.40.0/24' }
}
