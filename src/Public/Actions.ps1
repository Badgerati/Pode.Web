function Update-PodeWebTable {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        $Data,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter()]
        [hashtable[]]
        $Columns,

        [Parameter()]
        [switch]
        $Paginate,

        [Parameter()]
        [int]
        $PageIndex,

        [Parameter()]
        [int]
        $TotalItemCount,

        [switch]
        $Force
    )

    begin {
        $items = @()
    }

    process {
        $items += $Data
    }

    end {
        # columns
        $_columns = [ordered]@{}
        if ((($null -eq $Columns) -or ($Columns.Length -eq 0)) -and ($null -ne $ElementData.Columns) -and ($ElementData.Columns.Length -gt 0)) {
            $Columns = $ElementData.Columns
        }

        if (($null -ne $Columns) -and ($Columns.Length -gt 0)) {
            foreach ($col in $Columns) {
                $_columns[$col.Key] = $col
            }
        }

        # paging
        $maxPages = 0
        $totalItems = 0
        $pageSize = 20

        # - is table paginated?
        if ($Paginate -or (($PageIndex -gt 0) -and ($TotalItemCount -gt 0))) {
            if (!$Force -and ($null -ne $ElementData) -and ($ElementData.ObjectType -ieq 'Table')) {
                if (!$ElementData.Paging.Enabled) {
                    throw "You cannot paginate a table that does not have paging enabled: $($ElementData.ID)"
                }

                $pageSize = $ElementData.Paging.Size
            }

            if (![string]::IsNullOrWhiteSpace($WebEvent.Data['PageSize'])) {
                $pageSize = [int]$WebEvent.Data['PageSize']
            }
        }

        # - dynamic paging
        if (($PageIndex -gt 0) -and ($TotalItemCount -gt 0)) {
            $totalItems = $TotalItemCount

            $maxPages = [int][math]::Ceiling(($totalItems / $pageSize))
            if ($pageIndex -gt $maxPages) {
                $pageIndex = $maxPages
            }

            if ($items.Length -gt $pageSize) {
                $items = $items[0 .. ($pageSize - 1)]
            }
        }

        # - auto-paging
        elseif ($Paginate) {
            $pageIndex = 1
            $totalItems = $items.Length

            if ($null -ne $WebEvent) {
                $_index = [int]$WebEvent.Data['PageIndex']

                if ($_index -gt 0) {
                    $pageIndex = $_index
                }
            }

            $maxPages = [int][math]::Ceiling(($totalItems / $pageSize))
            if ($pageIndex -gt $maxPages) {
                $pageIndex = $maxPages
            }

            $items = $items[(($pageIndex - 1) * $pageSize) .. (($pageIndex * $pageSize) - 1)]
        }

        # table output
        Send-PodeWebAction -Value @{
            Operation  = 'Update'
            ObjectType = 'Table'
            Data       = $items
            ID         = $Id
            Name       = $Name
            Columns    = $_columns
            Paging     = @{
                Index = $pageIndex
                Size  = $pageSize
                Total = $totalItems
                Max   = $maxPages
            }
        }
    }
}

function Sync-PodeWebTable {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Sync'
        ObjectType = 'Table'
        ID         = $Id
        Name       = $Name
    }
}

function Clear-PodeWebTable {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'Table'
        ID         = $Id
        Name       = $Name
    }
}

function Hide-PodeWebTableColumn {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string]
        $Key
    )

    Send-PodeWebAction -Value @{
        Operation     = 'Hide'
        ObjectType    = 'Table'
        SubObjectType = 'Column'
        ID            = $Id
        Name          = $Name
        Key           = $Key
    }
}

function Show-PodeWebTableColumn {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string]
        $Key
    )

    Send-PodeWebAction -Value @{
        Operation     = 'Show'
        ObjectType    = 'Table'
        SubObjectType = 'Column'
        ID            = $Id
        Name          = $Name
        Key           = $Key
    }
}

function Update-PodeWebTableRow {
    [CmdletBinding(DefaultParameterSetName = 'Name_and_DataValue')]
    param(
        [Parameter(ValueFromPipeline = $true)]
        $Data,

        [Parameter(Mandatory = $true, ParameterSetName = 'ID_and_DataValue')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ID_and_Index')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name_and_DataValue')]
        [Parameter(Mandatory = $true, ParameterSetName = 'Name_and_Index')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'ID_and_DataValue')]
        [Parameter(Mandatory = $true, ParameterSetName = 'Name_and_DataValue')]
        [string]
        $DataValue,

        [Parameter(Mandatory = $true, ParameterSetName = 'ID_and_Index')]
        [Parameter(Mandatory = $true, ParameterSetName = 'Name_and_Index')]
        [int]
        $Index,

        [Parameter()]
        [string]
        $BackgroundColour,

        [Parameter()]
        [string]
        $Colour
    )

    Send-PodeWebAction -Value @{
        Operation        = 'Update'
        ObjectType       = 'Table'
        SubObjectType    = 'Row'
        ID               = $Id
        Name             = $Name
        Row              = @{
            Type      = $PSCmdlet.ParameterSetName.ToLowerInvariant()
            DataValue = $DataValue
            Index     = $Index
        }
        Data             = $Data
        BackgroundColour = $BackgroundColour
        Colour           = $Colour
    }
}

function Update-PodeWebChart {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        $Data,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    begin {
        $items = @()
    }

    process {
        if ($Data.Values -isnot [array]) {
            if ($Data.Values -is [hashtable]) {
                $Data.Values = @($Data.Values)
            }
            else {
                $Data.Values = @(@{
                        Key   = 'Default'
                        Value = $Data.Values
                    })
            }
        }

        $items += $Data
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Update'
            ObjectType = 'Chart'
            Data       = $items
            ID         = $Id
            Name       = $Name
        }
    }
}

function ConvertTo-PodeWebChartData {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        $Data,

        [Parameter(Mandatory = $true)]
        [Alias('Label')]
        [string]
        $LabelProperty,

        [Parameter(Mandatory = $true)]
        [Alias('Dataset')]
        [string[]]
        $DatasetProperty
    )

    begin {
        $items = @()
    }

    process {
        $items += $Data
    }

    end {
        foreach ($item in $items) {
            @{
                Key    = $item.$LabelProperty
                Values = @(foreach ($prop in $DatasetProperty) {
                        @{
                            Key   = $prop
                            Value = $item.$prop
                        }
                    })
            }
        }
    }
}

function Sync-PodeWebChart {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Sync'
        ObjectType = 'Chart'
        ID         = $Id
        Name       = $Name
    }
}

function Clear-PodeWebChart {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'Chart'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebCredential {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter()]
        [string]
        $UsernameValue,

        [Parameter()]
        [string]
        $PasswordValue,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [switch]
        $ReadOnly,

        [switch]
        $Disabled
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Credential'
        Values     = @{
            Username = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'UsernameValue' -Value $UsernameValue)
            Password = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'PasswordValue' -Value $PasswordValue)
        }
        ID         = $Id
        Name       = $Name
        ReadOnly   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'ReadOnly' -Value $ReadOnly.IsPresent)
        Disabled   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Disabled' -Value $Disabled.IsPresent)
    }
}

function Clear-PodeWebCredential {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'Credential'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebDateTime {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter()]
        [string]
        $DateValue,

        [Parameter()]
        [string]
        $TimeValue,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [switch]
        $ReadOnly,

        [switch]
        $Disabled
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'DateTime'
        Values     = @{
            Date = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'DateValue' -Value $DateValue)
            Time = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'TimeValue' -Value $TimeValue)
        }
        ID         = $Id
        Name       = $Name
        ReadOnly   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'ReadOnly' -Value $ReadOnly.IsPresent)
        Disabled   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Disabled' -Value $Disabled.IsPresent)
    }
}

function Clear-PodeWebDateTime {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'DateTime'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebMinMax {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter()]
        [double]
        $MinValue,

        [Parameter()]
        [double]
        $MaxValue,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [switch]
        $ReadOnly,

        [switch]
        $Disabled
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'MinMax'
        Values     = @{
            Min = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'MinValue' -Value $MinValue)
            Max = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'MaxValue' -Value $MaxValue)
        }
        ID         = $Id
        Name       = $Name
        ReadOnly   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'ReadOnly' -Value $ReadOnly.IsPresent)
        Disabled   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Disabled' -Value $Disabled.IsPresent)
    }
}

function Clear-PodeWebMinMax {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'MinMax'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebTextbox {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(ValueFromPipeline = $true)]
        [ValidateNotNull()]
        [Alias('Data')]
        $Value,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter()]
        [switch]
        $AsJson,

        [Parameter()]
        [switch]
        $JsonInline,

        [switch]
        $ReadOnly,

        [switch]
        $Disabled
    )

    begin {
        $items = @()
    }

    process {
        $items += $Value
    }

    end {
        if (!$AsJson -and ($items.Length -gt 0)) {
            $items = ($items | Out-String).Trim()
        }

        Send-PodeWebAction -Value @{
            Operation  = 'Update'
            ObjectType = 'Textbox'
            Value      = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Value' -Value $items)
            ID         = $Id
            Name       = $Name
            AsJson     = $AsJson.IsPresent
            JsonInline = $JsonInline.IsPresent
            ReadOnly   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'ReadOnly' -Value $ReadOnly.IsPresent)
            Disabled   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Disabled' -Value $Disabled.IsPresent)
        }
    }
}

function Clear-PodeWebTextbox {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter()]
        [switch]
        $Multiline
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'Textbox'
        ID         = $Id
        Name       = $Name
        Multiline  = $Multiline.IsPresent
    }
}

function Show-PodeWebToast {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string]
        $Message,

        [Parameter()]
        [string]
        $Title = 'Message',

        [Parameter()]
        [int]
        $Duration = 3000,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [object]
        $Icon = 'information'
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrWhiteSpace($Message)) {
            $items += $Message
        }
    }

    end {
        if ($Duration -le 0) {
            $Duration = 3000
        }

        foreach ($msg in $items) {
            Send-PodeWebAction -Value @{
                Operation  = 'Show'
                ObjectType = 'Toast'
                Message    = [System.Net.WebUtility]::HtmlEncode($msg)
                Title      = [System.Net.WebUtility]::HtmlEncode($Title)
                Duration   = $Duration
                Icon       = (Protect-PodeWebIconType -Icon $Icon -Element 'Toast')
            }
        }
    }
}

function Show-PodeWebValidation {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true)]
        [string]
        $Message
    )

    Send-PodeWebAction -Value @{
        Operation     = 'Show'
        ObjectType    = 'Element'
        SubObjectType = 'Validation'
        Name          = $Name
        ID            = $Id
        Message       = [System.Net.WebUtility]::HtmlEncode($Message)
    }
}

function Reset-PodeWebForm {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Reset'
        ObjectType = 'Form'
        ID         = $Id
        Name       = $Name
    }
}

function Submit-PodeWebForm {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Submit'
        ObjectType = 'Form'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebText {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string]
        $Value
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Element'
        ID         = $Id
        Value      = [System.Net.WebUtility]::HtmlEncode($Value)
    }
}

function Update-PodeWebCodeBlock {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter(ValueFromPipeline = $true)]
        [string]
        $Value,

        [Parameter()]
        [string]
        $Language = [string]::Empty
    )

    # value
    if ([string]::IsNullOrWhiteSpace($Value)) {
        $Value = [string]::Empty
    }

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'CodeBlock'
        ID         = $Id
        Value      = [System.Net.WebUtility]::HtmlEncode($Value.TrimEnd().Trim("`r", "`n"))
        Language   = $Language.ToLowerInvariant()
    }
}

function Select-PodeWebSelectOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string]
        $OptionName
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Select'
        ObjectType = 'Select'
        Name       = $Name
        ID         = $Id
        OptionName = [System.Net.WebUtility]::HtmlEncode($OptionName)
    }
}

function Add-PodeWebSelectOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [hashtable[]]
        $Option,

        [Parameter()]
        [string]
        $GroupName
    )

    begin {
        $items = @()
    }

    process {
        if ($null -ne $Option) {
            $items += $Option
        }
    }

    end {
        # ensure options are only of type option or option-group
        if ([string]::IsNullOrEmpty($GroupName)) {
            if (!(Test-PodeWebContent -Content $items -ComponentType Element -ObjectType 'Option', 'Option-Group')) {
                throw 'A Select can only contain Options or Option Groups'
            }
        }
        else {
            if (!(Test-PodeWebContent -Content $items -ComponentType Element -ObjectType 'Option')) {
                throw 'A Select Option Group can only contain Options'
            }
        }

        Send-PodeWebAction -Value @{
            Operation  = 'Add'
            ObjectType = 'Select'
            Name       = $Name
            ID         = $Id
            Options    = $items
            GroupName  = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'GroupName' -Value $GroupName)
        }
    }
}

function Remove-PodeWebSelectOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(ValueFromPipeline = $true)]
        [string[]]
        $OptionName,

        [Parameter()]
        [string[]]
        $GroupName
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Remove'
            ObjectType = 'Select'
            Name       = $Name
            ID         = $Id
            OptionName = $items
            GroupName  = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'GroupName' -Value $GroupName)
        }
    }
}

function Update-PodeWebSelect {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(ValueFromPipeline = $true)]
        [hashtable[]]
        $Options,

        [Parameter()]
        [ValidateSet(1, [int]::MaxValue)]
        [int]
        $Size,

        [switch]
        $Disabled,

        [switch]
        $Multiple
    )

    begin {
        $items = @()
    }

    process {
        if ($null -ne $Options) {
            $items += $Options
        }
    }

    end {
        if (!(Test-PodeWebContent -Content $items -ComponentType Element -ObjectType 'Option', 'Option-Group')) {
            throw 'A Select can only contain Options or Option Groups'
        }

        Send-PodeWebAction -Value @{
            Operation  = 'Update'
            ObjectType = 'Select'
            Name       = $Name
            ID         = $Id
            Options    = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Options' -Value $items)
            Size       = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Size' -Value $Size)
            Multiple   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Multiple' -Value $Multiple.IsPresent)
            Disabled   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Disabled' -Value $Disabled.IsPresent)
        }
    }
}

function Clear-PodeWebSelect {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'Select'
        Name       = $Name
        ID         = $Id
    }
}

function Sync-PodeWebSelect {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Sync'
        ObjectType = 'Select'
        Name       = $Name
        ID         = $Id
    }
}

function Select-PodeWebDatalistOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string]
        $Value
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Select'
        ObjectType = 'Datalist'
        Name       = $Name
        ID         = $Id
        Value      = [System.Net.WebUtility]::HtmlEncode($Value)
    }
}

function Add-PodeWebDatalistOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [hashtable[]]
        $Option,

        [switch]
        $NoAutoSelect
    )

    begin {
        $items = @()
    }

    process {
        if ($null -ne $Option) {
            $items += $Option
        }
    }

    end {
        # ensure options are only of type option
        if (!(Test-PodeWebContent -Content $items -ComponentType Element -ObjectType 'Option')) {
            throw 'A Datalist can only contain Options'
        }

        Send-PodeWebAction -Value @{
            Operation    = 'Add'
            ObjectType   = 'Datalist'
            Name         = $Name
            ID           = $Id
            Options      = $items
            NoAutoSelect = $NoAutoSelect.IsPresent
        }
    }
}

function Remove-PodeWebDatalistOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string[]]
        $OptionName,

        [switch]
        $NoAutoSelect
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation    = 'Remove'
            ObjectType   = 'Datalist'
            Name         = $Name
            ID           = $Id
            OptionName   = $items
            NoAutoSelect = $NoAutoSelect.IsPresent
        }
    }
}

function Update-PodeWebDatalist {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(ValueFromPipeline = $true)]
        [hashtable[]]
        $Options,

        [switch]
        $ReadOnly,

        [switch]
        $Disabled,

        [switch]
        $NoAutoSelect
    )

    begin {
        $items = @()
    }

    process {
        if ($null -ne $Options) {
            $items += $Options
        }
    }

    end {
        if (!(Test-PodeWebContent -Content $items -ComponentType Element -ObjectType 'Option')) {
            throw 'A Datalist can only contain Options'
        }

        Send-PodeWebAction -Value @{
            Operation    = 'Update'
            ObjectType   = 'Datalist'
            Name         = $Name
            ID           = $Id
            Options      = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Options' -Value $items)
            ReadOnly     = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'ReadOnly' -Value $ReadOnly.IsPresent)
            Disabled     = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Disabled' -Value $Disabled.IsPresent)
            NoAutoSelect = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'NoAutoSelect' -Value $NoAutoSelect.IsPresent)
        }
    }
}

function Clear-PodeWebDatalist {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'Datalist'
        Name       = $Name
        ID         = $Id
    }
}

function Sync-PodeWebDatalist {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Sync'
        ObjectType = 'Datalist'
        Name       = $Name
        ID         = $Id
    }
}

function Update-PodeWebBadge {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter()]
        [string]
        $Value,

        [Parameter()]
        [ValidateSet('', 'Blue', 'Grey', 'Green', 'Red', 'Yellow', 'Cyan', 'Light', 'Dark')]
        [string]
        $Colour = ''
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Badge'
        ID         = $Id
        Colour     = $Colour
        Value      = [System.Net.WebUtility]::HtmlEncode($Value)
    }
}

function Update-PodeWebCheckbox {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(ValueFromPipeline = $true)]
        [hashtable[]]
        $Options,

        [switch]
        $Disabled,

        [switch]
        $Required,

        [Alias('Checked')]
        [switch]
        $Selected
    )

    begin {
        $items = @()
    }

    process {
        if ($null -ne $Options) {
            $items += $Options
        }
    }

    end {
        if (!(Test-PodeWebContent -Content $items -ComponentType Element -ObjectType 'Option')) {
            throw 'A Checkbox can only contain Options'
        }

        Send-PodeWebAction -Value @{
            Operation  = 'Update'
            ObjectType = 'Checkbox'
            Name       = $Name
            ID         = $Id
            Options    = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Options' -Value $items)
            Disabled   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Disabled' -Value $Disabled.IsPresent)
            Required   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Required' -Value $Required.IsPresent)
            Selected   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Selected' -Value $Selected.IsPresent)
        }
    }
}

function Enable-PodeWebCheckbox {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(ValueFromPipeline = $true)]
        [string[]]
        $OptionName
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Enable'
            ObjectType = 'Checkbox'
            ID         = $Id
            Name       = $Name
            OptionName = $items
        }
    }
}

function Disable-PodeWebCheckbox {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(ValueFromPipeline = $true)]
        [string[]]
        $OptionName
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Disable'
            ObjectType = 'Checkbox'
            ID         = $Id
            Name       = $Name
            OptionName = $items
        }
    }
}

function Select-PodeWebCheckbox {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(ValueFromPipeline = $true)]
        [string[]]
        $OptionName
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Select'
            ObjectType = 'Checkbox'
            Name       = $Name
            ID         = $Id
            OptionName = $items
        }
    }
}

function Reset-PodeWebCheckbox {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(ValueFromPipeline = $true)]
        [string[]]
        $OptionName
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Reset'
            ObjectType = 'Checkbox'
            Name       = $Name
            ID         = $Id
            OptionName = $items
        }
    }
}

function Add-PodeWebCheckboxOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [hashtable[]]
        $Option
    )

    begin {
        $items = @()
    }

    process {
        if ($null -ne $Option) {
            $items += $Option
        }
    }

    end {
        # ensure options are only of type option
        if (!(Test-PodeWebContent -Content $items -ComponentType Element -ObjectType 'Option')) {
            throw 'A Checkbox can only contain Options'
        }

        Send-PodeWebAction -Value @{
            Operation  = 'Add'
            ObjectType = 'Checkbox'
            Name       = $Name
            ID         = $Id
            Options    = $items
        }
    }
}

function Remove-PodeWebCheckboxOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string[]]
        $OptionName
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Remove'
            ObjectType = 'Checkbox'
            Name       = $Name
            ID         = $Id
            OptionName = $items
        }
    }
}

function Clear-PodeWebCheckbox {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'Checkbox'
        Name       = $Name
        ID         = $Id
    }
}

function Sync-PodeWebCheckbox {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Sync'
        ObjectType = 'Checkbox'
        Name       = $Name
        ID         = $Id
    }
}

function Update-PodeWebRadio {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(ValueFromPipeline = $true)]
        [hashtable[]]
        $Options,

        [switch]
        $Disabled,

        [switch]
        $Required
    )

    begin {
        $items = @()
    }

    process {
        if ($null -ne $Options) {
            $items += $Options
        }
    }

    end {
        if (!(Test-PodeWebContent -Content $items -ComponentType Element -ObjectType 'Option')) {
            throw 'A Radio can only contain Options'
        }

        Send-PodeWebAction -Value @{
            Operation  = 'Update'
            ObjectType = 'Radio'
            Name       = $Name
            ID         = $Id
            Options    = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Options' -Value $items)
            Disabled   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Disabled' -Value $Disabled.IsPresent)
            Required   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Required' -Value $Required.IsPresent)
        }
    }
}

function Enable-PodeWebRadio {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(ValueFromPipeline = $true)]
        [string[]]
        $OptionName
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Enable'
            ObjectType = 'Radio'
            ID         = $Id
            Name       = $Name
            OptionName = $items
        }
    }
}

function Disable-PodeWebRadio {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(ValueFromPipeline = $true)]
        [string[]]
        $OptionName
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Disable'
            ObjectType = 'Radio'
            ID         = $Id
            Name       = $Name
            OptionName = $items
        }
    }
}

function Select-PodeWebRadio {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string]
        $OptionName
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Select'
        ObjectType = 'Radio'
        Name       = $Name
        ID         = $Id
        OptionName = $OptionName
    }
}

function Reset-PodeWebRadio {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string]
        $OptionName
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Reset'
        ObjectType = 'Radio'
        Name       = $Name
        ID         = $Id
        OptionName = $OptionName
    }
}

function Add-PodeWebRadioOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [hashtable[]]
        $Option
    )

    begin {
        $items = @()
    }

    process {
        if ($null -ne $Option) {
            $items += $Option
        }
    }

    end {
        # ensure options are only of type option
        if (!(Test-PodeWebContent -Content $items -ComponentType Element -ObjectType 'Option')) {
            throw 'A Radio can only contain Options'
        }

        Send-PodeWebAction -Value @{
            Operation  = 'Add'
            ObjectType = 'Radio'
            Name       = $Name
            ID         = $Id
            Options    = $items
        }
    }
}

function Remove-PodeWebRadioOption {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string[]]
        $OptionName
    )

    begin {
        $items = @()
    }

    process {
        if (![string]::IsNullOrEmpty($OptionName)) {
            $items += $OptionName
        }
    }

    end {
        Send-PodeWebAction -Value @{
            Operation  = 'Remove'
            ObjectType = 'Radio'
            Name       = $Name
            ID         = $Id
            OptionName = $items
        }
    }
}

function Clear-PodeWebRadio {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'Radio'
        Name       = $Name
        ID         = $Id
    }
}

function Sync-PodeWebRadio {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Sync'
        ObjectType = 'Radio'
        Name       = $Name
        ID         = $Id
    }
}

function Show-PodeWebModal {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter()]
        [string]
        $DataValue,

        [Parameter()]
        [hashtable[]]
        $Actions
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Show'
        ObjectType = 'Modal'
        ID         = $Id
        Name       = $Name
        DataValue  = $DataValue
        Actions    = $Actions
    }
}

function Hide-PodeWebModal {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Hide'
        ObjectType = 'Modal'
        ID         = $Id
        Name       = $Name
    }
}

function Out-PodeWebError {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Message
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Out'
        ObjectType = 'Error'
        Message    = $Message
    }
}

function Show-PodeWebNotification {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Title,

        [Parameter()]
        [string]
        $Body,

        [Parameter()]
        [string]
        $IconUrl
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Show'
        ObjectType = 'Notification'
        Title      = $Title
        Body       = $Body
        IconUrl    = (Add-PodeWebAppPath -Url $IconUrl)
    }
}

function Move-PodeWebPage {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Name,

        [Parameter()]
        [string]
        $Group,

        [Parameter()]
        [string]
        $DataValue,

        [Parameter()]
        [hashtable]
        $QueryProperty,

        [switch]
        $NewTab
    )

    # error if DataValue supplied, and QueryProperty contains a "Value" key
    $hasDataValue = ![string]::IsNullOrWhiteSpace($DataValue)

    if ($hasDataValue -and ($null -ne $QueryProperty) -and $QueryProperty.ContainsKey('Value')) {
        throw "You cannot specify both 'DataValue' and a 'Value' key in 'QueryProperty', for Move-PodeWebPage."
    }

    # build page url, and sanitize spaces
    $page = ((Get-PodeWebPagePath -Name $Name -Group $Group) -replace '\s+', '+')

    # add the DataValue as a query string if provided
    if ($hasDataValue) {
        $page += "?Value=$([System.Web.HttpUtility]::UrlEncode($DataValue))"
    }

    # add any additional query properties
    if ($null -ne $QueryProperty) {
        $separator = '?'

        foreach ($key in $QueryProperty.Keys) {
            if ($hasDataValue) {
                $separator = '&'
            }

            $page += "$($separator)$($key)=$([System.Web.HttpUtility]::UrlEncode($QueryProperty[$key]))"
            $separator = '&'
        }
    }

    # send the move action to the web client
    Send-PodeWebAction -Value @{
        Operation  = 'Move'
        ObjectType = 'Href'
        Url        = $page
        NewTab     = $NewTab.IsPresent
    }
}

function Move-PodeWebUrl {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Url,

        [switch]
        $NewTab
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Move'
        ObjectType = 'Href'
        Url        = (Add-PodeWebAppPath -Url $Url)
        NewTab     = $NewTab.IsPresent
    }
}

function Move-PodeWebTabs {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter()]
        [ValidateSet('Next', 'Previous')]
        [string]
        $Direction = 'Next'
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Move'
        ObjectType = 'Tabs'
        ID         = $Id
        Name       = $Name
        Direction  = $Direction.ToLowerInvariant()
    }
}

function Open-PodeWebTab {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Open'
        ObjectType = 'Tab'
        ID         = $Id
        Name       = $Name
    }
}

function Move-PodeWebAccordion {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter()]
        [ValidateSet('Next', 'Previous')]
        [string]
        $Direction = 'Next'
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Move'
        ObjectType = 'Accordion'
        ID         = $Id
        Name       = $Name
        Direction  = $Direction.ToLowerInvariant()
    }
}

function Close-PodeWebAccordion {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Close'
        ObjectType = 'Accordion'
        ID         = $Id
        Name       = $Name
    }
}

function Open-PodeWebBellow {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Open'
        ObjectType = 'Bellow'
        ID         = $Id
        Name       = $Name
    }
}

function Close-PodeWebBellow {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Close'
        ObjectType = 'Bellow'
        ID         = $Id
        Name       = $Name
    }
}

function Reset-PodeWebPage {
    [CmdletBinding()]
    param()

    Send-PodeWebAction -Value @{
        Operation  = 'Reset'
        ObjectType = 'Page'
    }
}

function Update-PodeWebProgress {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter()]
        [int]
        $Value = -1,

        [Parameter()]
        [ValidateSet('', 'Blue', 'Grey', 'Green', 'Red', 'Yellow', 'Cyan', 'Light', 'Dark')]
        [string]
        $Colour = ''
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Progress'
        ID         = $Id
        Name       = $Name
        Colour     = $Colour
        Value      = $Value
    }
}

function Reset-PodeWebProgress {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Reset'
        ObjectType = 'Progress'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebTile {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(ValueFromPipeline = $true)]
        [string]
        $Value,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter()]
        [ValidateSet('', 'Blue', 'Grey', 'Green', 'Red', 'Yellow', 'Cyan', 'Light', 'Dark')]
        [string]
        $Colour = '',

        [Parameter()]
        [object]
        $Icon
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Tile'
        Value      = [System.Net.WebUtility]::HtmlEncode($Value)
        ID         = $Id
        Name       = $Name
        Colour     = $Colour
        Icon       = (Protect-PodeWebIconType -Icon $Icon -Element 'Tile')
    }
}

function Sync-PodeWebTile {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Sync'
        ObjectType = 'Tile'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebTheme {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Name
    )

    # does the theme exist?
    if (!(Test-PodeWebTheme -Name $Name)) {
        throw "Theme does not exist: $($Name)"
    }

    # is this an inbuilt theme?
    $isInbuilt = Test-PodeWebTheme -Name $Name -Type Inbuilt
    $base = [string]::Empty
    $url = [string]::Empty

    # if it's not inbuilt, retrieve the custom theme details and get the Base theme and URL
    if (!$isInbuilt) {
        $theme = (Get-PodeWebState -Name 'custom-themes').Themes[$Name]
        $base = $theme.Base
        $url = $theme.Url
    }

    # send the theme update action
    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Theme'
        Name       = $Name.ToLowerInvariant()
        IsInbuilt  = $isInbuilt
        Base       = $base
        Url        = $url
    }
}

function Reset-PodeWebTheme {
    [CmdletBinding()]
    param()

    Send-PodeWebAction -Value @{
        Operation  = 'Reset'
        ObjectType = 'Theme'
    }
}

function Show-PodeWebElement {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    # update element
    if ($null -ne $Element) {
        $Element.Visible = $false
        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation  = 'Show'
            ObjectType = 'Element'
            ID         = $Id
            Type       = $ObjectType
            Name       = $Name
        }
    }
}

function Set-PodeWebDisplay {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [ValidateSet('Block', 'Inline', 'Inline-Block', 'Flex', 'Inline-Flex', 'None')]
        [string]
        $Value
    )

    # update element
    if ($null -ne $Element) {
        if ($null -eq $Element.Css) {
            $Element.Css = @{}
        }

        $Element.Css.Display = $Value
        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Set'
            ObjectType    = 'Element'
            SubObjectType = 'Display'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Value         = $Value
        }
    }
}

function Set-PodeWebMargin {
    [CmdletBinding(DefaultParameterSetName = 'IdAll')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'ElementAll', ValueFromPipeline = $true)]
        [Parameter(Mandatory = $true, ParameterSetName = 'ElementSplit', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'IdAll')]
        [Parameter(Mandatory = $true, ParameterSetName = 'IdSplit')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'NameAll')]
        [Parameter(Mandatory = $true, ParameterSetName = 'NameSplit')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'NameAll')]
        [Parameter(Mandatory = $true, ParameterSetName = 'NameSplit')]
        [string]
        $Name,

        [Parameter(ParameterSetName = 'ElementAll')]
        [Parameter(ParameterSetName = 'IdAll')]
        [Parameter(ParameterSetName = 'NameAll')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Value = -1,

        [Parameter(ParameterSetName = 'ElementSplit')]
        [Parameter(ParameterSetName = 'IdSplit')]
        [Parameter(ParameterSetName = 'NameSplit')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Top = -1,

        [Parameter(ParameterSetName = 'ElementSplit')]
        [Parameter(ParameterSetName = 'IdSplit')]
        [Parameter(ParameterSetName = 'NameSplit')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Bottom = -1,

        [Parameter(ParameterSetName = 'ElementSplit')]
        [Parameter(ParameterSetName = 'IdSplit')]
        [Parameter(ParameterSetName = 'NameSplit')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Left = -1,

        [Parameter(ParameterSetName = 'ElementSplit')]
        [Parameter(ParameterSetName = 'IdSplit')]
        [Parameter(ParameterSetName = 'NameSplit')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Right = -1
    )

    if ($Value -gt -1) {
        $margin = @{
            All = $Value
        }
    }
    else {
        $margin = @{
            Top    = $Top
            Bottom = $Bottom
            Left   = $Left
            Right  = $Right
        }
    }

    # update element
    if ($null -ne $Element) {
        if ($null -eq $Element.Css) {
            $Element.Css = @{}
        }

        $Element.Css.Margin = $margin
        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Set'
            ObjectType    = 'Element'
            SubObjectType = 'Margin'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Value         = $margin
        }
    }
}

function Set-PodeWebPadding {
    [CmdletBinding(DefaultParameterSetName = 'IdAll')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'ElementAll', ValueFromPipeline = $true)]
        [Parameter(Mandatory = $true, ParameterSetName = 'ElementSplit', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'IdAll')]
        [Parameter(Mandatory = $true, ParameterSetName = 'IdSplit')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'NameAll')]
        [Parameter(Mandatory = $true, ParameterSetName = 'NameSplit')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'NameAll')]
        [Parameter(Mandatory = $true, ParameterSetName = 'NameSplit')]
        [string]
        $Name,

        [Parameter(ParameterSetName = 'ElementAll')]
        [Parameter(ParameterSetName = 'IdAll')]
        [Parameter(ParameterSetName = 'NameAll')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Value = -1,

        [Parameter(ParameterSetName = 'ElementSplit')]
        [Parameter(ParameterSetName = 'IdSplit')]
        [Parameter(ParameterSetName = 'NameSplit')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Top = -1,

        [Parameter(ParameterSetName = 'ElementSplit')]
        [Parameter(ParameterSetName = 'IdSplit')]
        [Parameter(ParameterSetName = 'NameSplit')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Bottom = -1,

        [Parameter(ParameterSetName = 'ElementSplit')]
        [Parameter(ParameterSetName = 'IdSplit')]
        [Parameter(ParameterSetName = 'NameSplit')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Left = -1,

        [Parameter(ParameterSetName = 'ElementSplit')]
        [Parameter(ParameterSetName = 'IdSplit')]
        [Parameter(ParameterSetName = 'NameSplit')]
        [ValidateSet(0, 1, 2, 3, 4, 5)]
        [int]
        $Right = -1
    )

    if ($Value -gt -1) {
        $padding = @{
            All = $Value
        }
    }
    else {
        $padding = @{
            Top    = $Top
            Bottom = $Bottom
            Left   = $Left
            Right  = $Right
        }
    }

    # update element
    if ($null -ne $Element) {
        if ($null -eq $Element.Css) {
            $Element.Css = @{}
        }

        $Element.Css.Padding = $padding
        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Set'
            ObjectType    = 'Element'
            SubObjectType = 'Padding'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Value         = $padding
        }
    }
}

function Hide-PodeWebElement {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    # update element
    if ($null -ne $Element) {
        $Element.Visible = $false
        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation  = 'Hide'
            ObjectType = 'Element'
            ID         = $Id
            Type       = $ObjectType
            Name       = $Name
        }
    }
}

function Show-PodeWebSpinner {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation     = 'Show'
        ObjectType    = 'Element'
        SubObjectType = 'Spinner'
        ID            = $Id
        Type          = $ObjectType
        Name          = $Name
    }
}

function Hide-PodeWebSpinner {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation     = 'Hide'
        ObjectType    = 'Element'
        SubObjectType = 'Spinner'
        ID            = $Id
        Type          = $ObjectType
        Name          = $Name
    }
}

function Add-PodeWebStyle {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string]
        $Key,

        [Parameter()]
        [string]
        $Value,

        [Parameter()]
        [ValidateSet('Element', 'Container')]
        [string]
        $Scope = 'Element'
    )

    # update element
    if ($null -ne $Element) {
        if ($null -eq $Element.Css) {
            $Element.Css = @{}
        }

        if ($null -eq $Element.Css.Styles) {
            $Element.Css.Styles = @{}
        }

        $Element.Css.Styles[$key] = @{
            Value = $Value
            Scope = $Scope
        }

        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Add'
            ObjectType    = 'Element'
            SubObjectType = 'Style'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Key           = $Key
            Value         = $Value
            Scope         = $Scope
        }
    }
}

function Remove-PodeWebStyle {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string]
        $Key,

        [Parameter()]
        [ValidateSet('Element', 'Container')]
        [string]
        $Scope = 'Element'
    )

    # update element
    if ($null -ne $Element) {
        if (($null -ne $Element.Css) -and ($null -ne $Element.Css.Styles)) {
            $null = $Element.Css.Styles.Remove($Key)
        }

        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Remove'
            ObjectType    = 'Element'
            SubObjectType = 'Style'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Key           = $Key
            Scope         = $Scope
        }
    }
}

function Add-PodeWebClass {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string[]]
        $Value,

        [Parameter()]
        [ValidateSet('Element', 'Container')]
        [string]
        $Scope = 'Element'
    )

    # update element
    if ($null -ne $Element) {
        if ($null -eq $Element.Css) {
            $Element.Css = @{}
        }

        if ($null -eq $Element.Css.Classes) {
            $Element.Css.Classes = @{}
        }

        foreach ($v in $Value) {
            $Element.Css.Classes[$v] = @{
                Scope = $Scope
            }
        }

        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Add'
            ObjectType    = 'Element'
            SubObjectType = 'Class'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Value         = $Value
            Scope         = $Scope
        }
    }
}

function Remove-PodeWebClass {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string[]]
        $Value,

        [Parameter()]
        [ValidateSet('Element', 'Container')]
        [string]
        $Scope = 'Element'
    )

    # update element
    if ($null -ne $Element) {
        if (($null -ne $Element.Css) -and ($null -ne $Element.Css.Classes)) {
            foreach ($v in $Value) {
                $null = $Element.Css.Classes.Remove($v)
            }
        }

        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Remove'
            ObjectType    = 'Element'
            SubObjectType = 'Class'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Value         = $Value
            Scope         = $Scope
        }
    }
}

function Rename-PodeWebClass {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string]
        $From,

        [Parameter(Mandatory = $true)]
        [string]
        $To,

        [Parameter()]
        [ValidateSet('Element', 'Container')]
        [string]
        $Scope = 'Element'
    )

    # update element
    if ($null -ne $Element) {
        return $Element |
            Remove-PodeWebClass -Value $From -Scope $Scope |
            Add-PodeWebClass -Value $To -Scope $Scope
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Rename'
            ObjectType    = 'Element'
            SubObjectType = 'Class'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            From          = $From
            To            = $To
            Scope         = $Scope
        }
    }
}

function Switch-PodeWebClass {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string]
        $Value,

        [Parameter()]
        [ValidateSet('Toggle', 'Add', 'Remove')]
        [string]
        $State = 'Toggle',

        [Parameter()]
        [ValidateSet('Element', 'Container')]
        [string]
        $Scope = 'Element'
    )

    # update element
    if ($null -ne $Element) {
        switch ($State.ToLowerInvariant()) {
            'add' {
                $Element = $Element | Add-PodeWebClass -Value $Value -Scope $Scope
            }

            'remove' {
                $Element = $Element | Remove-PodeWebClass -Value $Value -Scope $Scope
            }

            'toggle' {
                if (($null -ne $Element.Css.Classes) -and $Element.Css.Classes.ContainsKey($Value)) {
                    $Element = $Element | Remove-PodeWebClass -Value $Value -Scope $Scope
                }
                else {
                    $Element = $Element | Add-PodeWebClass -Value $Value -Scope $Scope
                }
            }
        }

        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Switch'
            ObjectType    = 'Element'
            SubObjectType = 'Class'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Value         = $Value
            State         = $State
            Scope         = $Scope
        }
    }
}

function Add-PodeWebAttribute {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string]
        $Key,

        [Parameter(Mandatory = $true)]
        [string]
        $Value,

        [Parameter()]
        [ValidateSet('Element', 'Container')]
        [string]
        $Scope = 'Element'
    )

    # update element
    if ($null -ne $Element) {
        if ($null -eq $Element.Attributes) {
            $Element.Attributes = @{}
        }

        $Element.Attributes[$Key] = @{
            Value = $Value
            Scope = $Scope
        }

        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Add'
            ObjectType    = 'Element'
            SubObjectType = 'Attribute'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Key           = $Key
            Value         = $Value
            Scope         = $Scope
        }
    }
}

function Remove-PodeWebAttribute {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Element', ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [Alias('Type')]
        [string]
        $ObjectType,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true)]
        [string]
        $Key,

        [Parameter()]
        [ValidateSet('Element', 'Container')]
        [string]
        $Scope = 'Element'
    )

    # update element
    if ($null -ne $Element) {
        if ($null -ne $Element.Attributes) {
            $null = $Element.Attributes.Remove($Key)
        }

        return $Element
    }

    # send frontend action
    else {
        Send-PodeWebAction -Value @{
            Operation     = 'Remove'
            ObjectType    = 'Element'
            SubObjectType = 'Attribute'
            ID            = $Id
            Type          = $ObjectType
            Name          = $Name
            Key           = $Key
            Scope         = $Scope
        }
    }
}

function Out-PodeWebElement {
    [CmdletBinding(DefaultParameterSetName = 'Render')]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [hashtable]
        $Element,

        [Parameter(ParameterSetName = 'Render')]
        [ValidateSet('Append', 'After', 'Before')]
        [string]
        $AppendType = 'After',

        [Parameter(ParameterSetName = 'Reference')]
        [switch]
        $AsReference,

        [switch]
        $PassThru
    )

    if ($Element.Operation -inotin @('new', 'use')) {
        throw 'Out-PodeWebElement can only be used for creating new elements, or element references'
    }

    if ($AsReference -and [string]::IsNullOrEmpty($Element.ID)) {
        throw 'An ID is required for an element to be created as a reference'
    }

    $Element.Output = @{
        AppendType  = $AppendType
        AsReference = $AsReference.IsPresent
    }

    Send-PodeWebAction -Value $Element -PassThru:$PassThru
}

function Start-PodeWebFileStream {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Start'
        ObjectType = 'File-Stream'
        ID         = $Id
        Name       = $Name
    }
}

function Stop-PodeWebFileStream {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Stop'
        ObjectType = 'File-Stream'
        ID         = $Id
        Name       = $Name
    }
}

function Restart-PodeWebFileStream {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Restart'
        ObjectType = 'File-Stream'
        ID         = $Id
        Name       = $Name
    }
}

function Clear-PodeWebFileStream {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'File-Stream'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebFileStream {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter()]
        [string]
        $Url
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'File-Stream'
        ID         = $Id
        Name       = $Name
        Url        = (Add-PodeWebAppPath -Url $Url)
    }
}

function Start-PodeWebAudio {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Start'
        ObjectType = 'Audio'
        ID         = $Id
        Name       = $Name
    }
}

function Stop-PodeWebAudio {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Stop'
        ObjectType = 'Audio'
        ID         = $Id
        Name       = $Name
    }
}

function Reset-PodeWebAudio {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Reset'
        ObjectType = 'Audio'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebAudio {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter()]
        [hashtable[]]
        $Source,

        [Parameter()]
        [hashtable[]]
        $Track
    )

    if (!(Test-PodeWebContent -Content $Source -ComponentType Element -ObjectType AudioSource)) {
        throw 'Audio sources can only contain AudioSource elements'
    }

    if (!(Test-PodeWebContent -Content $Track -ComponentType Element -ObjectType MediaTrack)) {
        throw 'Audio tracks can only contain MediaTrack elements'
    }

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Audio'
        ID         = $Id
        Name       = $Name
        Sources    = $Source
        Tracks     = $Track
    }
}

function Start-PodeWebVideo {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Start'
        ObjectType = 'Video'
        ID         = $Id
        Name       = $Name
    }
}

function Stop-PodeWebVideo {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Stop'
        ObjectType = 'Video'
        ID         = $Id
        Name       = $Name
    }
}

function Reset-PodeWebVideo {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Reset'
        ObjectType = 'Video'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebVideo {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter()]
        [hashtable[]]
        $Source,

        [Parameter()]
        [hashtable[]]
        $Track,

        [Parameter()]
        [string]
        $Thumbnail
    )

    if (!(Test-PodeWebContent -Content $Source -ComponentType Element -ObjectType VideoSource)) {
        throw 'Video sources can only contain VideoSource elements'
    }

    if (!(Test-PodeWebContent -Content $Track -ComponentType Element -ObjectType MediaTrack)) {
        throw 'Video tracks can only contain MediaTrack elements'
    }

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Video'
        ID         = $Id
        Name       = $Name
        Sources    = $Source
        Tracks     = $Track
        Thumbnail  = $Thumbnail
    }
}

function Update-PodeWebCodeEditor {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter()]
        [string]
        $Value,

        [Parameter()]
        [string]
        $Language
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Code-Editor'
        ID         = $Id
        Name       = $Name
        Value      = $Value
        Language   = $Language
    }
}

function Clear-PodeWebCodeEditor {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Clear'
        ObjectType = 'Code-Editor'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebIFrame {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter()]
        [string]
        $Url,

        [Parameter()]
        [string]
        $Title
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'IFrame'
        ID         = $Id
        Name       = $Name
        Url        = $Url
        Title      = $Title
    }
}

function Enable-PodeWebButton {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Enable'
        ObjectType = 'Button'
        ID         = $Id
        Name       = $Name
    }
}

function Disable-PodeWebButton {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Disable'
        ObjectType = 'Button'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebButton {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter()]
        [string]
        $DisplayName,

        [Parameter()]
        [string]
        $ClickName,

        [Parameter()]
        [object]
        $Icon,

        [Parameter()]
        [ValidateSet('', 'Blue', 'Grey', 'Green', 'Red', 'Yellow', 'Cyan', 'Light', 'Dark')]
        [string]
        $Colour = '',

        [Parameter()]
        [ValidateSet('', 'Normal', 'Small', 'Large')]
        [string]
        $Size = '',

        [Parameter()]
        [string]
        $Url,

        [Parameter()]
        [string]
        $DataValue,

        [switch]
        $Outline,

        [switch]
        $FullWidth,

        [switch]
        $NewTab
    )

    Send-PodeWebAction -Value @{
        Operation   = 'Update'
        ObjectType  = 'Button'
        ID          = $Id
        Name        = $Name
        Colour      = $Colour
        Outline     = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Outline' -Value $Outline.IsPresent)
        Size        = $Size
        FullWidth   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'FullWidth' -Value $FullWidth.IsPresent)
        DisplayName = [System.Net.WebUtility]::HtmlEncode($DisplayName)
        ClickName   = [System.Net.WebUtility]::HtmlEncode($ClickName)
        Icon        = (Protect-PodeWebIconType -Icon $Icon -Element 'Button')
        Url         = $Url
        DataValue   = $DataValue
        NewTab      = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'NewTab' -Value $NewTab.IsPresent)
    }
}

function Invoke-PodeWebButton {
    [CmdletBinding(DefaultParameterSetName = 'Id')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Invoke'
        ObjectType = 'Button'
        ID         = $Id
        Name       = $Name
    }
}

function Update-PodeWebRaw {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string]
        $Value
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Raw'
        ID         = $Id
        Value      = $Value
    }
}

function Update-PodeWebHeader {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter(ValueFromPipeline = $true)]
        [string]
        $Value,

        [Parameter()]
        [object]
        $Icon,

        [Parameter()]
        [ValidateSet(0, 1, 2, 3, 4, 5, 6)]
        [int]
        $Size = 0
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Header'
        ID         = $Id
        Value      = $Value
        Icon       = (Protect-PodeWebIconType -Icon $Icon -Element 'Header')
        Size       = $Size
    }
}

function Update-PodeWebImage {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter()]
        [string]
        $Source,

        [Parameter()]
        [string]
        $Title,

        [Parameter()]
        [string]
        $Height,

        [Parameter()]
        [string]
        $Width
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Image'
        ID         = $Id
        Source     = (Add-PodeWebAppPath -Url $Source)
        Title      = $Title
        Height     = (ConvertTo-PodeWebSize -Value $Height -Default 'auto' -Type 'px' -AllowNull)
        Width      = (ConvertTo-PodeWebSize -Value $Width -Default 'auto' -Type 'px' -AllowNull)
    }
}

function Update-PodeWebIcon {
    [CmdletBinding(DefaultParameterSetName = 'Rotate')]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter()]
        [string]
        $Name,

        [Parameter()]
        [string]
        $Colour = $null,

        [Parameter()]
        [string]
        $Title = $null,

        [Parameter(ParameterSetName = 'Flip')]
        [ValidateSet('', 'Horizontal', 'Vertical')]
        [string]
        $Flip = '',

        [Parameter(ParameterSetName = 'Rotate')]
        [ValidateSet(-1, 0, 45, 90, 135, 180, 225, 270, 315)]
        [int]
        $Rotate = -1,

        [Parameter()]
        [ValidateSet(-1, 0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50)]
        [int]
        $Size = -1,

        [Parameter()]
        [hashtable]
        $ToggleIcon = $null,

        [Parameter()]
        [hashtable]
        $HoverIcon = $null,

        [switch]
        $Spin
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Icon'
        ID         = $Id
        Name       = $Name
        Colour     = $Colour
        Title      = $Title
        Flip       = $Flip
        Rotate     = $Rotate
        Size       = $Size
        Spin       = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Spin' -Value $Spin.IsPresent)
        Icons      = @{
            Toggle = $ToggleIcon
            Hover  = $HoverIcon
        }
    }
}

function Switch-PodeWebIcon {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter()]
        [ValidateSet('Default', 'Base', 'Toggle', 'Hover')]
        [string]
        $State = 'Default'
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Switch'
        ObjectType = 'Icon'
        ID         = $Id
        State      = $State
    }
}

function Hide-PodeWebSenderSpinner {
    [CmdletBinding()]
    param()

    if ([string]::IsNullOrEmpty($WebEvent.Metadata.SenderId)) {
        return
    }

    Send-PodeWebAction -Value @{
        Operation     = 'Hide'
        ObjectType    = 'Element'
        SubObjectType = 'Spinner'
        UUID          = $WebEvent.Metadata.SenderId
    }
}

function Update-PodeWebElementGroup {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter()]
        [string]
        $SubmitButtonId
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Element-Group'
        ID         = $Id
        SubmitId   = $SubmitButtonId
    }
}

function Reset-PodeWebElementGroup {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Reset'
        ObjectType = 'Element-Group'
        ID         = $Id
    }
}

function Submit-PodeWebElementGroup {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Submit'
        ObjectType = 'Element-Group'
        ID         = $Id
    }
}

function Enable-PodeWebLink {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Enable'
        ObjectType = 'Link'
        ID         = $Id
    }
}

function Disable-PodeWebLink {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Disable'
        ObjectType = 'Link'
        ID         = $Id
    }
}

function Update-PodeWebLink {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]
        $Id,

        [Parameter()]
        [string]
        $Url,

        [Parameter()]
        [string]
        $Value,

        [switch]
        $NewTab
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Link'
        ID         = $Id
        Url        = (Add-PodeWebAppPath -Url $Url)
        Value      = [System.Net.WebUtility]::HtmlEncode($Value)
        NewTab     = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'NewTab' -Value $NewTab.IsPresent)
    }
}

function Update-PodeWebRange {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(ValueFromPipeline = $true)]
        [int]
        $Value,

        [Parameter()]
        [int]
        $Min,

        [Parameter()]
        [int]
        $Max,

        [Parameter()]
        [ValidateRange(0.1, [double]::MaxValue)]
        [double]
        $Step,

        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [switch]
        $Disabled,

        [switch]
        $AsDelta
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Update'
        ObjectType = 'Range'
        Value      = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Value' -Value $Value)
        Min        = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Min' -Value $Min)
        Max        = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Max' -Value $Max)
        Step       = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Step' -Value $Step)
        ID         = $Id
        Name       = $Name
        Disabled   = (Test-PodeWebParameter -Parameters $PSBoundParameters -Name 'Disabled' -Value $Disabled.IsPresent)
        AsDelta    = $AsDelta.IsPresent
    }
}

function Step-PodeWebRange {
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Name')]
        [string]
        $Name,

        [Parameter(Mandatory = $true, ParameterSetName = 'Id')]
        [string]
        $Id,

        [Parameter(Mandatory = $true)]
        [ValidateSet('Increase', 'Decrease')]
        [string]
        $Direction
    )

    Send-PodeWebAction -Value @{
        Operation  = 'Step'
        ObjectType = 'Range'
        ID         = $Id
        Name       = $Name
        Direction  = $Direction.ToLowerInvariant()
    }
}