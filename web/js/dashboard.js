const fmtVND = v => new Intl.NumberFormat('vi-VN').format(Math.round(v)) + '₫';

/* LINE CHART */
if (hasLineChart) {

new Chart(document.getElementById('lineChart'), {
  type: 'line',
  data: {
    labels: chartLabels,
    datasets: [
      {
        label: 'Doanh thu',
        data: chartRevenue,
        borderColor: '#1565c0',
        backgroundColor: 'rgba(21,101,192,.10)',
        borderWidth: 2.5,
        pointRadius: 4,
        tension: 0.35
      },
      {
        label: 'Tiền vốn',
        data: chartCost,
        borderColor: '#ef6c00',
        backgroundColor: 'rgba(239,108,0,.10)',
        borderWidth: 2.5,
        pointRadius: 4,
        tension: 0.35
      },
      {
        label: 'Lợi nhuận',
        data: chartProfit,
        borderColor: '#2e7d32',
        backgroundColor: 'rgba(46,125,50,.10)',
        borderWidth: 2.5,
        pointRadius: 4,
        tension: 0.35
      }
    ]
  },
  options: {
    responsive: true,
    maintainAspectRatio: false
  }
});

}


/* BAR CHART */

if (hasBarChart) {

new Chart(document.getElementById('barChart'), {
  type: 'bar',
  data: {
    labels: productLabels,
    datasets: [{
      label: 'Số lượng bán',
      data: productData,
      backgroundColor: [
        'rgba(233,69,96,.85)',
        'rgba(21,101,192,.85)',
        'rgba(46,125,50,.85)',
        'rgba(230,81,0,.85)',
        'rgba(106,27,154,.85)'
      ],
      borderRadius: 6
    }]
  },
  options: {
    responsive: true,
    maintainAspectRatio: false
  }
});

}