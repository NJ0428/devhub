import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class TransactionHistoryCard extends StatelessWidget {
  const TransactionHistoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final transactions = [
      _Transaction('결제 #10231', '2020.03.19 오후 2:45', '₩250,000', '완료'),
      _Transaction('결제 #10232', '2020.03.19 오후 3:15', '₩180,000', '완료'),
      _Transaction('결제 #10233', '2020.03.19 오후 4:00', '₩320,000', '완료'),
      _Transaction('결제 #10234', '2020.03.20 오전 9:30', '₩150,000', '완료'),
      _Transaction('결제 #10235', '2020.03.20 오전 11:00', '₩420,000', '완료'),
      _Transaction('결제 #10236', '2020.03.20 오후 2:00', '₩95,000', '대기중'),
      _Transaction('결제 #10237', '2020.03.20 오후 4:30', '₩275,000', '완료'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '거래 내역',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.ellipsis,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.background),
              columns: const [
                DataColumn(
                  label: Text(
                    '결제 번호',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    '날짜 및 시간',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    '금액',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    '상태',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
              rows: transactions.map((t) => _buildRow(t)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildRow(_Transaction transaction) {
    return DataRow(
      cells: [
        DataCell(
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                transaction.paymentNumber,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        DataCell(Text(
          transaction.dateTime,
          style: const TextStyle(color: AppColors.textMuted),
        )),
        DataCell(Text(
          transaction.amount,
          style: const TextStyle(fontWeight: FontWeight.w600),
        )),
        DataCell(_buildStatusBadge(transaction.status)),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case '완료':
        bgColor = AppColors.success.withValues(alpha: 0.1);
        textColor = AppColors.success;
        break;
      case '대기중':
        bgColor = AppColors.warning.withValues(alpha: 0.1);
        textColor = AppColors.warning;
        break;
      default:
        bgColor = AppColors.secondary.withValues(alpha: 0.1);
        textColor = AppColors.secondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Transaction {
  final String paymentNumber;
  final String dateTime;
  final String amount;
  final String status;

  _Transaction(this.paymentNumber, this.dateTime, this.amount, this.status);
}

class NewCustomersCard extends StatelessWidget {
  const NewCustomersCard({super.key});

  @override
  Widget build(BuildContext context) {
    final customers = [
      _Customer('김민수', '그래픽 디자이너', null, '김'),
      _Customer('이지은', '영업 담당', null, '이'),
      _Customer('박준혁', '프론트엔드 개발자', null, '박'),
      _Customer('최서연', 'CEO', null, '최'),
      _Customer('정우진', '웹 디자이너', null, '정'),
      _Customer('한소희', '마케팅', null, '한'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '신규 고객',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.ellipsis,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            itemCount: customers.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final customer = customers[index];
              return _buildCustomerItem(customer);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerItem(_Customer customer) {
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.success,
      AppColors.info,
      AppColors.warning,
      AppColors.danger,
    ];
    final color = colors[customer.name.length % colors.length];

    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: color,
          child: Text(
            customer.initials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                customer.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                customer.role,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const FaIcon(
            FontAwesomeIcons.envelope,
            size: 14,
            color: AppColors.textMuted,
          ),
          onPressed: () {},
        ),
        IconButton(
          icon: const FaIcon(
            FontAwesomeIcons.ban,
            size: 14,
            color: AppColors.danger,
          ),
          onPressed: () {},
        ),
      ],
    );
  }
}

class _Customer {
  final String name;
  final String role;
  final String? avatar;
  final String initials;

  _Customer(this.name, this.role, this.avatar, this.initials);
}
