import { ItemFilter, ItemStatus } from '../models/ItemModel';
import { SelectOption } from '../models/SelectOption';
import { ITEM_CATEGORIES, STATUS_OPTIONS, SORT_OPTIONS } from '../utils/Constants';

@Component
export struct FilterBar {
  @Prop filter: ItemFilter;
  onFilterChange: (filter: ItemFilter) => void = () => {};

  build() {
    Column() {
      // 搜索框
      Row() {
        TextInput({ placeholder: '搜索物品名称、品牌或位置' })
          .width('100%')
          .height(36)
          .backgroundColor('#F3F4F6')
          .fontSize(14)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.onFilterChange({ searchTerm: value });
          });
      }
      .width('100%')
      .margin({ bottom: 12 });

      // 筛选选项
      Row() {
        // 分类筛选
        this.FilterSelect(
          '分类',
          this.filter.category || '全部',
          this.createCategoryOptions(),
          (value: string) => {
            const newFilter: ItemFilter = {
          status: this.filter.status,
          category: value || undefined,
          sortBy: this.filter.sortBy,
          sortOrder: this.filter.sortOrder
        };
        this.onFilterChange(newFilter);
          }
        );

        // 状态筛选
        this.FilterSelect(
          '状态',
          this.filter.status ? STATUS_OPTIONS.find(s => s.value === this.filter.status)?.label || '全部' : '全部',
          this.createStatusOptions(),
          (value: string) => {
            this.onFilterChange({ status: value ? value as ItemStatus : undefined });
          }
        );

        // 排序筛选
        this.FilterSelect(
          '排序',
          this.filter.sortBy ? SORT_OPTIONS.find(s => s.value === this.filter.sortBy)?.label || '默认' : '默认',
          this.createSortOptions(),
          (value: string) => {
            this.onFilterChange({
              sortBy: value ? value as 'name' | 'expiryDate' | 'purchaseDate' | 'quantity' : undefined,
              sortOrder: value ? (this.filter.sortOrder || 'asc') : undefined
            });
          }
        );
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);

      // 排序方向切换
      if (this.filter.sortBy) {
        Row() {
          Text('排序方向:')
            .fontSize(12)
            .fontColor('#6B7280')
            .margin({ right: 8 });

          Button(this.filter.sortOrder === 'asc' ? '升序' : '降序')
            .fontSize(10)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor(this.filter.sortOrder === 'asc' ? '#3B82F6' : '#EF4444')
            .onClick(() => {
              this.onFilterChange({
                sortOrder: this.filter.sortOrder === 'asc' ? 'desc' : 'asc'
              });
            });
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .margin({ top: 8 });
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .border({ width: 1, color: '#E5E7EB' });
  }

  @Builder FilterSelect(
    label: string,
    currentValue: string,
    options: SelectOption[],
    onValueChange: (value: string) => void
  ) {
    Column() {
      Text(label)
        .fontSize(10)
        .fontColor('#6B7280')
        .margin({ bottom: 4 });

      Select(this.createSelectOptions(currentValue, options))
        .selected(0)
        .value(currentValue)
        .font({ size: 12 })
        .onSelect((index: number, value: string) => {
          if (index === 0) {
            onValueChange('');
          } else {
            const selectedOption = options[index - 1];
            onValueChange(selectedOption.value);
          }
        });
    }
    .alignItems(HorizontalAlign.Center);
  }

  private createCategoryOptions(): SelectOption[] {
    const options: SelectOption[] = [{ value: '', label: '全部' }];
    for (let i = 0; i < ITEM_CATEGORIES.length; i++) {
      options.push({ value: ITEM_CATEGORIES[i].value, label: ITEM_CATEGORIES[i].label });
    }
    return options;
  }

  private createStatusOptions(): SelectOption[] {
    const options: SelectOption[] = [{ value: '', label: '全部' }];
    for (let i = 0; i < STATUS_OPTIONS.length; i++) {
      options.push({ value: STATUS_OPTIONS[i].value, label: STATUS_OPTIONS[i].label });
    }
    return options;
  }

  private createSortOptions(): SelectOption[] {
    const options: SelectOption[] = [{ value: '', label: '默认' }];
    for (let i = 0; i < SORT_OPTIONS.length; i++) {
      options.push({ value: SORT_OPTIONS[i].value, label: SORT_OPTIONS[i].label });
    }
    return options;
  }

  private createSelectOptions(currentValue: string, options: SelectOption[]): SelectOption[] {
    const selectOptions: SelectOption[] = [{ value: currentValue, label: currentValue }];
    for (let i = 0; i < options.length; i++) {
      if (options[i].value !== currentValue) {
        selectOptions.push({ value: options[i].value, label: options[i].label });
      }
    }
    return selectOptions;
  }
}